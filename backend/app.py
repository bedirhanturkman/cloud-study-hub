"""HTTP API and S3 event entry points. Package as app.py at the zip root."""
import base64
import hashlib
import hmac
import json
import os
import re
import uuid
from datetime import datetime, timezone
from urllib.parse import unquote_plus

import boto3
from botocore.config import Config
from botocore.exceptions import ClientError

LIMIT = 10 * 1024 * 1024
TYPES = {"application/pdf": b"%PDF-", "image/png": b"\x89PNG\r\n\x1a\n", "image/jpeg": b"\xff\xd8\xff"}
SIGNED = ("PK", "SK", "key", "version", "size", "type", "sha256", "name")


class Problem(Exception):
    def __init__(self, status, message):
        super().__init__(message)
        self.status = status


def table():
    return boto3.resource("dynamodb").Table(os.environ["TABLE"])


def s3():
    return boto3.client("s3", config=Config(signature_version="s3v4", s3={"addressing_style": "virtual"}))


def guid(value):
    return str(uuid.UUID(value))


def signature(item, version=None):
    args = {"SecretId": os.environ["SECRET"]}
    if version:
        args["VersionId"] = version
    secret = boto3.client("secretsmanager").get_secret_value(**args)
    key = secret.get("SecretBinary") or secret["SecretString"].encode()
    payload = json.dumps([str(item[k]) for k in SIGNED], separators=(",", ":")).encode()
    return hmac.new(key, payload, hashlib.sha256).hexdigest(), secret["VersionId"]


def public(item):
    return {k: v for k, v in item.items() if k in {"id", "title", "completed", "name", "status", "created", "type", "size", "sha256"}}


def purge_versions(obj):
    client = s3()
    bucket = os.environ["BUCKET"]
    # Restart at the first page after each batch. Never delete prefix matches.
    for _ in range(10):
        page = client.list_object_versions(Bucket=bucket, Prefix=obj, MaxKeys=1000)
        versions = [{"Key": obj, "VersionId": v["VersionId"]}
                    for group in ("Versions", "DeleteMarkers")
                    for v in page.get(group, []) if v["Key"] == obj]
        if not versions:
            return
        result = client.delete_objects(Bucket=bucket, Delete={"Objects": versions})
        if result.get("Errors"):
            break
    raise Problem(503, "File removal incomplete. Please retry Delete.")


def dispatch(event):
    claims = event.get("requestContext", {}).get("authorizer", {}).get("jwt", {}).get("claims", {})
    if "access_as_user" not in claims.get("scp", "").split():
        raise Problem(403, "Missing delegated scope")
    try:
        owner = guid(claims["tid"]) + "#" + guid(claims["oid"])
    except (ValueError, TypeError, KeyError, AttributeError):
        raise Problem(403, "Invalid user identity") from None
    pk = "USER#" + owner
    method, path = event["routeKey"].split(" ", 1)
    db = table()
    kind = "TASK#" if path.startswith("/tasks") else "FILE#"
    if method == "GET" and path in ("/tasks", "/files"):
        cursor = (event.get("queryStringParameters") or {}).get("cursor")
        opts = {"ExclusiveStartKey": {"PK": pk, "SK": kind + guid(cursor)}} if cursor else {}
        result = db.query(KeyConditionExpression="PK = :pk AND begins_with(SK, :kind)",
                          ExpressionAttributeValues={":pk": pk, ":kind": kind}, Limit=50,
                          ConsistentRead=kind == "FILE#", **opts)
        last = result.get("LastEvaluatedKey", {}).get("SK")
        return 200, {"items": [public(i) for i in result["Items"]], "cursor": last[len(kind):] if last else None}
    raw = event.get("body") or "{}"
    body = json.loads(base64.b64decode(raw) if event.get("isBase64Encoded") else raw)
    if not isinstance(body, dict):
        raise Problem(400, "Expected an object")
    ident = str(uuid.uuid4()) if method == "POST" else guid(event["pathParameters"]["id"])
    key = {"PK": pk, "SK": kind + ident}
    if method == "POST":
        item = {**key, "id": ident, "created": datetime.now(timezone.utc).isoformat()}
        if path == "/tasks":
            item.update(title=title(body), completed=False)
            db.put_item(Item=item, ConditionExpression="attribute_not_exists(SK)")
            return 201, public(item)
        if path == "/files/uploads":
            name, mime, size = body.get("name"), body.get("type"), body.get("size")
            if not isinstance(name, str) or not re.fullmatch(r"[^/\\\x00-\x1f\x7f]{1,128}", name) or mime not in TYPES or type(size) is not int or not 0 < size <= LIMIT:
                raise Problem(400, "Invalid filename, type or size (maximum 10 MiB)")
            obj = "uploads/" + owner.replace("#", "/") + "/" + ident
            item.update(name=name, type=mime, size=size, key=obj, status="pending")
            post = s3().generate_presigned_post(os.environ["BUCKET"], obj, Fields={"Content-Type": mime},
                       Conditions=[{"Content-Type": mime}, ["content-length-range", size, size]], ExpiresIn=300)
            db.put_item(Item=item, ConditionExpression="attribute_not_exists(SK)")
            return 201, {"file": public(item), "upload": post}
    if path == "/tasks/{id}" and method == "DELETE":
        db.delete_item(Key=key, ConditionExpression="attribute_exists(SK)")
        return 204, None
    if path == "/tasks/{id}" and method == "PATCH":
        if not body or set(body) - {"title", "completed"} or ("completed" in body and type(body["completed"]) is not bool):
            raise Problem(400, "Invalid task update")
        if "title" in body:
            body["title"] = title(body)
        result = db.update_item(Key=key, ConditionExpression="attribute_exists(SK)",
            UpdateExpression="SET " + ", ".join(f"#{k}=:{k}" for k in body),
            ExpressionAttributeNames={"#" + k: k for k in body},
            ExpressionAttributeValues={":" + k: v for k, v in body.items()}, ReturnValues="ALL_NEW")
        return 200, public(result["Attributes"])
    if path == "/files/{id}" and method == "DELETE":
        obj = "uploads/" + owner.replace("#", "/") + "/" + ident
        conditions = dict(Key=key, ExpressionAttributeNames={"#key": "key", "#s": "status"},
                          ExpressionAttributeValues={":obj": obj, ":deleting": "deleting"})
        # Atomic ownership check and retryable barrier against processor updates.
        db.update_item(**conditions, ConditionExpression="#key=:obj",
                       UpdateExpression="SET #s=:deleting")
        purge_versions(obj)
        db.delete_item(**conditions, ConditionExpression="#key=:obj AND #s=:deleting")
        return 204, None
    if path == "/files/{id}/download" and method == "GET":
        item = db.get_item(Key=key, ConsistentRead=True).get("Item")
        if not item:
            raise Problem(404, "Not found")
        if item["status"] != "ready" or not hmac.compare_digest(signature(item, item["secretVersion"])[0], item["mac"]):
            raise Problem(409, "File is not verified")
        url = s3().generate_presigned_url("get_object", Params={"Bucket": os.environ["BUCKET"], "Key": item["key"],
              "VersionId": item["version"], "ResponseContentDisposition": "attachment"}, ExpiresIn=120)
        return 200, {"url": url}
    raise Problem(404, "Not found")


def title(body):
    value = body.get("title")
    if not isinstance(value, str) or not 1 <= len(value.strip()) <= 160:
        raise Problem(400, "Title must contain 1 to 160 characters")
    return value.strip()


def api(event, context):
    try:
        status, data = dispatch(event)
    except Problem as exc:
        status, data = exc.status, {"error": str(exc)}
    except (ValueError, TypeError, AttributeError):
        status, data = 400, {"error": "Invalid request"}
    except ClientError as exc:
        missing = exc.response["Error"]["Code"] == "ConditionalCheckFailedException"
        status, data = (404, {"error": "Not found"}) if missing else (503, {"error": "Service unavailable"})
    return {"statusCode": status, "headers": {"content-type": "application/json", "cache-control": "no-store"},
            "body": "" if data is None else json.dumps(data, default=int)}


def process(event, context):
    for record in event.get("Records", []):
        src = record["s3"]
        obj = unquote_plus(src["object"]["key"])
        if src["bucket"]["name"] != os.environ["BUCKET"] or not obj.startswith("uploads/"):
            continue
        parts = obj.split("/")
        if len(parts) != 4:
            continue
        _, tenant, owner, ident = parts
        key = {"PK": f"USER#{tenant}#{owner}", "SK": "FILE#" + ident}
        db = table()
        item = db.get_item(Key=key, ConsistentRead=True).get("Item")
        # A still-valid presigned POST may finish after deletion. Only discard
        # the specific event version in the application's UUID namespace.
        if not item or item["status"] == "deleting":
            version = src["object"].get("versionId")
            if version and all(re.fullmatch(r"[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}", p)
                               for p in parts[1:]):
                s3().delete_object(Bucket=os.environ["BUCKET"], Key=obj, VersionId=version)
            continue
        if item["status"] != "pending" or obj != item["key"]:
            continue
        version = src["object"]["versionId"]
        response = s3().get_object(Bucket=os.environ["BUCKET"], Key=obj, VersionId=version)
        stream = response["Body"]
        try:
            data = stream.read(LIMIT + 1) if response["ContentLength"] <= LIMIT else b""
        finally:
            stream.close()
        changes = {"status": "rejected"}
        if len(data) == item["size"] and response["ContentType"] == item["type"] and data.startswith(TYPES[item["type"]]):
            changes.update(status="ready", version=version, sha256=hashlib.sha256(data).hexdigest())
            changes["mac"], changes["secretVersion"] = signature({**item, **changes})
        try:
            db.update_item(Key=key, ConditionExpression="#status=:pending",
                UpdateExpression="SET " + ", ".join(f"#{k}=:{k}" for k in changes),
                ExpressionAttributeNames={"#" + k: k for k in changes},
                ExpressionAttributeValues={**{":" + k: v for k, v in changes.items()}, ":pending": "pending"})
        except ClientError as exc:
            if exc.response["Error"]["Code"] != "ConditionalCheckFailedException":
                raise
