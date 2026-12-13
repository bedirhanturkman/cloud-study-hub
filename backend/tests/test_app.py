import hashlib
import json
import uuid

import boto3
import pytest
from moto import mock_aws
from backend import app


@pytest.fixture
def env(monkeypatch):
    for key, value in dict(AWS_DEFAULT_REGION="us-east-1", AWS_ACCESS_KEY_ID="testing",
                           AWS_SECRET_ACCESS_KEY="testing", TABLE="tasks", SECRET="hmac", BUCKET="study-files").items():
        monkeypatch.setenv(key, value)
    with mock_aws():
        boto3.client("dynamodb").create_table(TableName="tasks", BillingMode="PAY_PER_REQUEST",
            KeySchema=[{"AttributeName":k,"KeyType":t} for k,t in [("PK","HASH"),("SK","RANGE")]],
            AttributeDefinitions=[{"AttributeName":k,"AttributeType":"S"} for k in ("PK","SK")])
        app.s3().create_bucket(Bucket="study-files")
        app.s3().put_bucket_versioning(Bucket="study-files",VersioningConfiguration={"Status":"Enabled"})
        boto3.client("secretsmanager").create_secret(Name="hmac", SecretBinary=b"test-only")
        yield


tenant, owner, other = [str(uuid.uuid4()) for _ in range(3)]


def call(route, body=None, ident=None, who=owner, scope="access_as_user"):
    event = {"routeKey":route, "pathParameters":{"id":ident}, "body":json.dumps(body or {}),
             "requestContext":{"authorizer":{"jwt":{"claims":{"tid":tenant,"oid":who,"scp":scope}}}}}
    response=app.api(event,None)
    return response["statusCode"], json.loads(response["body"] or "null")


def test_tasks(env):
    code, task = call("POST /tasks", {"title":" Study ", "owner":other})
    assert code == 201 and task["title"] == "Study"
    ident=task["id"]
    assert call("GET /tasks", who=other)[1]["items"] == []
    assert call("PATCH /tasks/{id}", {"completed":True}, ident, other)[0] == 404
    assert call("PATCH /tasks/{id}", {"completed":True}, ident)[1]["completed"]
    assert call("DELETE /tasks/{id}", ident=ident, who=other)[0] == 404
    assert call("DELETE /tasks/{id}", ident=ident)[0] == 204
    assert call("GET /tasks")[1]["items"] == []


@pytest.mark.parametrize("body",[{"size":0,"name":"a.pdf","type":"application/pdf"},
    {"size":app.LIMIT+1,"name":"a.pdf","type":"application/pdf"},
    {"size":1,"name":"../x","type":"image/png"},{"size":1,"name":"a","type":"text/html"}])
def test_bad_upload(env,body):
    assert call("POST /files/uploads",body)[0] == 400


def test_bad_identity(env):
    assert call("GET /tasks",scope="other")[0] == 403
    assert call("GET /tasks",who="invalid")[0] == 403


@pytest.mark.parametrize("data,expected",[(b"%PDF-demo","ready"),(b"not a pdf","rejected")])
def test_file_flow(env,data,expected):
    mime="application/pdf"
    code, result=call("POST /files/uploads",{"type":mime,"size":len(data),"name":"test.pdf"})
    assert code == 201
    ident=result["file"]["id"]
    key=result["upload"]["fields"]["key"]
    version=app.s3().put_object(Bucket="study-files",Key=key,Body=data,ContentType=mime)["VersionId"]
    event={"Records":[{"s3":{"bucket":{"name":"study-files"},"object":{"key":key,"versionId":version}}}]}
    app.process(event,None)
    app.process(event,None)
    item=call("GET /files")[1]["items"][0]
    assert item["status"] == expected
    assert call("GET /files/{id}/download",ident=ident,who=other)[0] == 404
    if expected == "ready":
        assert item["sha256"] == hashlib.sha256(data).hexdigest()
        assert version in call("GET /files/{id}/download",ident=ident)[1]["url"]
        app.table().update_item(Key={"PK":f"USER#{tenant}#{owner}","SK":"FILE#"+ident},
            UpdateExpression="SET sha256=:v",ExpressionAttributeValues={":v":"tampered"})
    assert call("GET /files/{id}/download",ident=ident)[0] == 409
