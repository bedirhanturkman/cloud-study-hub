from unittest.mock import Mock

from backend.tests.test_app import app, call, env, upload_slot


def test_purge_across_batches(monkeypatch):
    client = Mock()
    monkeypatch.setattr(app, "s3", lambda: client)
    monkeypatch.setenv("BUCKET", "study-files")
    obj = "uploads/exact"
    versions = [{"Key": obj, "VersionId": str(i)} for i in range(1000)]
    marker = {"Key": obj, "VersionId": "marker"}
    other = {"Key": obj + "-other", "VersionId": "keep"}
    client.list_object_versions.side_effect = [
        {"Versions": versions, "IsTruncated": True},
        {"DeleteMarkers": [marker], "Versions": [other]},
        {"Versions": [other]},
    ]
    client.delete_objects.return_value = {}
    app.purge_versions(obj)
    assert [c.kwargs["Delete"]["Objects"] for c in client.delete_objects.call_args_list] == [versions, [marker]]


def test_delete_between_processor_read_and_update(env, monkeypatch):
    ident, obj = upload_slot()
    client = app.s3()
    args = dict(Bucket="study-files", Key=obj)
    version = client.put_object(**args, Body=b"%PDF-", ContentType="application/pdf")["VersionId"]
    event = {"Records": [{"s3": {"bucket": {"name": args["Bucket"]},
                                  "object": {"key": obj, "versionId": version}}}]}
    sign = app.signature

    def delete_while_signing(item):
        assert call("DELETE /files/{id}", ident=ident)[0] == 204
        return sign(item)

    monkeypatch.setattr(app, "signature", delete_while_signing)
    app.process(event, None)
    app.process(event, None)
    assert call("GET /files")[1]["items"] == []
    assert not client.list_object_versions(Bucket=args["Bucket"]).get("Versions")
