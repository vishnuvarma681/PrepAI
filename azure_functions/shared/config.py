import os


def get(name: str, default: str | None = None) -> str:
    value = os.environ.get(name, default)
    if not value:
        raise RuntimeError(f"Missing app setting: {name}")
    return value


MAX_FILE_BYTES = 5 * 1024 * 1024
MAX_JD_CHARS = 8000
MAX_RESUME_CHARS = 20000
