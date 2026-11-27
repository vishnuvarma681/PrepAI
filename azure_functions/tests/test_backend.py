import base64
import io
import json
import os
import sys
from unittest import mock

import pytest

sys.path.insert(0, os.path.dirname(os.path.dirname(__file__)))
os.environ.update(FIREBASE_PROJECT_ID="demo", FOUNDRY_PROJECT_ENDPOINT="https://x")

import azure.functions as func  # noqa: E402
from docx import Document  # noqa: E402

import function_app  # noqa: E402
from services import foundry_service, resume_parser  # noqa: E402
from shared.errors import ApiError  # noqa: E402

TEXT = "Jane Doe Software Engineer. Built REST APIs in Python and Flutter apps. " * 3


def make_docx() -> bytes:
    d = Document()
    d.add_paragraph(TEXT)
    buf = io.BytesIO()
    d.save(buf)
    return buf.getvalue()


def make_pdf() -> bytes:
    stream = f"BT /F1 12 Tf 10 100 Td ({TEXT[:100]}) Tj ET".encode()
    objs = [
        b"<< /Type /Catalog /Pages 2 0 R >>",
        b"<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
        b"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 600 200] /Contents 4 0 R "
        b"/Resources << /Font << /F1 5 0 R >> >> >>",
        b"<< /Length %d >>\nstream\n" % len(stream) + stream + b"\nendstream",
        b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>",
    ]
    out, offs = b"%PDF-1.4\n", []
    for i, o in enumerate(objs, 1):
        offs.append(len(out))
        out += b"%d 0 obj\n" % i + o + b"\nendobj\n"
    x = len(out)
    out += b"xref\n0 %d\n0000000000 65535 f \n" % (len(objs) + 1)
    out += b"".join(b"%010d 00000 n \n" % o for o in offs)
    out += b"trailer\n<< /Size %d /Root 1 0 R >>\nstartxref\n%d\n%%%%EOF" % (len(objs) + 1, x)
    return out


def req(body, auth="Bearer t", route="ats-score"):
    return func.HttpRequest(
        "POST", f"/api/{route}", body=json.dumps(body).encode(),
        headers={"Authorization": auth} if auth else {},
    )


def payload(name, data, jd="Looking for a Python engineer with REST API experience."):
    return {"fileName": name, "fileBase64": base64.b64encode(data).decode(), "jobDescription": jd}


def test_parse_docx_and_pdf():
    assert "Software Engineer" in resume_parser.extract_text("a.docx", make_docx())
    assert "Software Engineer" in resume_parser.extract_text("a.pdf", make_pdf())


@pytest.mark.parametrize("name,data", [("a.txt", b"x" * 100), ("a.pdf", b""), ("a.pdf", b"notapdf" * 20)])
def test_parse_rejects_bad_files(name, data):
    with pytest.raises(ApiError):
        resume_parser.extract_text(name, data)


def test_no_token_is_401():
    r = function_app.ats_score_route(req(payload("a.docx", make_docx()), auth=None))
    assert r.status_code == 401


def test_bad_token_is_401():
    r = function_app.ats_score_route(req(payload("a.docx", make_docx()), auth="Bearer bad"))
    assert r.status_code == 401


def test_ats_success_clamps_and_cleans():
    fake = {"atsScore": 250, "summary": "ok", "matchedKeywords": ["python"], "recommendations": "bad"}
    with mock.patch("services.firebase_auth_service.verify", return_value="u1"), \
         mock.patch.object(foundry_service, "run_agent", return_value=fake):
        r = function_app.ats_score_route(req(payload("a.docx", make_docx())))
    body = json.loads(r.get_body())
    assert r.status_code == 200 and body["atsScore"] == 100
    assert body["matchedKeywords"] == ["python"] and body["recommendations"] == []


def test_short_jd_and_bad_base64():
    with mock.patch("services.firebase_auth_service.verify", return_value="u1"):
        assert function_app.ats_score_route(req(payload("a.docx", make_docx(), jd="hi"))).status_code == 400
        bad = {"fileName": "a.pdf", "fileBase64": "!!!", "jobDescription": "x" * 50}
        assert function_app.ats_score_route(req(bad)).status_code == 400


def test_analyze_resume():
    fake = {"overallScore": 70, "improvedBullets": [{"original": "a", "improved": "b"}, "junk"]}
    with mock.patch("services.firebase_auth_service.verify", return_value="u1"), \
         mock.patch.object(foundry_service, "run_agent", return_value=fake):
        r = function_app.analyze_resume_route(req(payload("a.pdf", make_pdf()), route="analyze-resume"))
    assert json.loads(r.get_body())["improvedBullets"] == [{"original": "a", "improved": "b"}]


def test_parse_json_handles_fences():
    assert foundry_service.parse_json('```json\n{"a": 1}\n```') == {"a": 1}
    with pytest.raises(ApiError):
        foundry_service.parse_json("not json")
