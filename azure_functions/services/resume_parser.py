import io

from docx import Document
from pypdf import PdfReader

from shared import config
from shared.errors import ApiError


def extract_text(file_name: str, data: bytes) -> str:
    if not data:
        raise ApiError(400, "The file is empty.")
    if len(data) > config.MAX_FILE_BYTES:
        raise ApiError(400, "The file is too large (max 5 MB).")
    ext = file_name.rsplit(".", 1)[-1].lower() if "." in file_name else ""
    try:
        if ext == "pdf":
            text = _pdf(data)
        elif ext == "docx":
            text = _docx(data)
        else:
            raise ApiError(400, "Only PDF and DOCX files are supported.")
    except ApiError:
        raise
    except Exception:
        raise ApiError(400, "Could not read this file. It may be corrupted or password protected.")
    text = "\n".join(line.strip() for line in text.splitlines() if line.strip())
    if len(text) < 50:
        raise ApiError(
            422, "No readable text found. Scanned or image-only resumes are not supported."
        )
    return text[: config.MAX_RESUME_CHARS]


def _pdf(data: bytes) -> str:
    reader = PdfReader(io.BytesIO(data))
    if reader.is_encrypted:
        raise ApiError(400, "Password-protected PDFs are not supported.")
    return "\n".join((page.extract_text() or "") for page in reader.pages)


def _docx(data: bytes) -> str:
    doc = Document(io.BytesIO(data))
    parts = [p.text for p in doc.paragraphs]
    for table in doc.tables:
        for row in table.rows:
            parts.append(" | ".join(c.text for c in row.cells))
    return "\n".join(parts)
