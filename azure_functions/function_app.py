import base64
import binascii
import json
import logging

import azure.functions as func

from services import firebase_auth_service, foundry_service, resume_parser
from shared import config
from shared.errors import ApiError

app = func.FunctionApp(http_auth_level=func.AuthLevel.ANONYMOUS)


def _json(status: int, body: dict) -> func.HttpResponse:
    return func.HttpResponse(json.dumps(body), status_code=status, mimetype="application/json")


def _body(req: func.HttpRequest) -> dict:
    try:
        data = req.get_json()
    except ValueError:
        raise ApiError(400, "Invalid request body.")
    if not isinstance(data, dict):
        raise ApiError(400, "Invalid request body.")
    return data


def _resume_text(data: dict) -> str:
    name = str(data.get("fileName", ""))
    try:
        raw = base64.b64decode(str(data.get("fileBase64", "")), validate=True)
    except (binascii.Error, ValueError):
        raise ApiError(400, "The file could not be decoded.")
    return resume_parser.extract_text(name, raw)


def _clamp(value, lo=0, hi=100) -> int:
    try:
        return max(lo, min(hi, int(value)))
    except (TypeError, ValueError):
        return lo


def _str_list(value, limit=15) -> list:
    if not isinstance(value, list):
        return []
    return [str(v)[:500] for v in value[:limit]]


def _handle(req: func.HttpRequest, fn) -> func.HttpResponse:
    try:
        logging.warning("STEP 1: request received")
        firebase_auth_service.verify(req.headers.get("Authorization"))
        logging.warning("STEP 2: token verified")
        result = fn(_body(req))
        logging.warning("STEP 3: finished")
        return _json(200, result)
    except ApiError as e:
        logging.warning("ApiError %s: %s", e.status, e.message)
        return _json(e.status, {"error": e.message})
    except Exception:
        logging.exception("Unhandled error")
        return _json(500, {"error": "Something went wrong. Please try again."})


def ats_score(data: dict) -> dict:
    jd = str(data.get("jobDescription", "")).strip()
    if len(jd) < 30:
        raise ApiError(400, "Please paste a longer job description.")
    jd = jd[: config.MAX_JD_CHARS]
    resume = _resume_text(data)
    prompt = f"<RESUME>\n{resume}\n</RESUME>\n<JOB_DESCRIPTION>\n{jd}\n</JOB_DESCRIPTION>"
    r = foundry_service.run_agent(config.get("AGENT_ATS_NAME", "prepai-ats"), prompt)
    return {
        "atsScore": _clamp(r.get("atsScore")),
        "summary": str(r.get("summary", ""))[:1000],
        "matchedKeywords": _str_list(r.get("matchedKeywords")),
        "missingKeywords": _str_list(r.get("missingKeywords")),
        "strengths": _str_list(r.get("strengths")),
        "weaknesses": _str_list(r.get("weaknesses")),
        "recommendations": _str_list(r.get("recommendations")),
    }


def analyze_resume(data: dict) -> dict:
    resume = _resume_text(data)
    r = foundry_service.run_agent(
        config.get("AGENT_RESUME_NAME", "prepai-resume"), f"<RESUME>\n{resume}\n</RESUME>"
    )
    bullets = [
        {"original": str(b.get("original", ""))[:500], "improved": str(b.get("improved", ""))[:500]}
        for b in (r.get("improvedBullets") or [])[:8]
        if isinstance(b, dict)
    ]
    return {
        "overallScore": _clamp(r.get("overallScore")),
        "summary": str(r.get("summary", ""))[:1000],
        "strengths": _str_list(r.get("strengths"), 10),
        "weaknesses": _str_list(r.get("weaknesses"), 10),
        "improvedBullets": bullets,
        "suggestions": _str_list(r.get("suggestions"), 10),
    }


@app.route(route="health", methods=["GET"])
def health(req: func.HttpRequest) -> func.HttpResponse:
    return _json(200, {"status": "ok"})


@app.route(route="ats-score", methods=["POST"])
def ats_score_route(req: func.HttpRequest) -> func.HttpResponse:
    return _handle(req, ats_score)


@app.route(route="analyze-resume", methods=["POST"])
def analyze_resume_route(req: func.HttpRequest) -> func.HttpResponse:
    return _handle(req, analyze_resume)
