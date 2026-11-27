from google.auth.transport import requests as g_requests
from google.oauth2 import id_token

from shared import config
from shared.errors import ApiError

_request = g_requests.Request()


def verify(auth_header: str | None) -> str:
    """Returns the Firebase uid for a 'Bearer <idToken>' header, or raises 401."""
    if not auth_header or not auth_header.lower().startswith("bearer "):
        raise ApiError(401, "Please sign in again.")
    token = auth_header[7:].strip()
    try:
        claims = id_token.verify_firebase_token(
            token, _request, audience=config.get("FIREBASE_PROJECT_ID")
        )
    except Exception:
        claims = None
    if not claims or not claims.get("sub"):
        raise ApiError(401, "Your session is invalid or expired. Please sign in again.")
    return claims["sub"]
