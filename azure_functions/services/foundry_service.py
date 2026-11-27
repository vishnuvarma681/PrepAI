import json
import re

from azure.ai.projects import AIProjectClient
from azure.identity import DefaultAzureCredential

from shared import config
from shared.errors import ApiError

_credential = None


def _client() -> AIProjectClient:
    global _credential
    if _credential is None:
        # Works with `az login` locally and Managed Identity when deployed.
        _credential = DefaultAzureCredential()
    return AIProjectClient(
        endpoint=config.get("FOUNDRY_PROJECT_ENDPOINT"), credential=_credential
    )


def run_agent(agent_name: str, user_input: str) -> dict:
    """Sends one message to a Foundry agent and returns its reply parsed as JSON."""
    try:
        with _client() as project:
            with project.get_openai_client() as openai:
                conversation = openai.conversations.create()
                try:
                    response = openai.responses.create(
                        conversation=conversation.id,
                        input=user_input,
                        extra_body={
                            "agent_reference": {"name": agent_name, "type": "agent_reference"}
                        },
                    )
                    text = response.output_text
                finally:
                    try:
                        openai.conversations.delete(conversation_id=conversation.id)
                    except Exception:
                        pass
    except ApiError:
        raise
    except Exception:
        raise ApiError(502, "The AI service is unavailable right now. Please try again.")
    return parse_json(text)


def parse_json(text: str) -> dict:
    cleaned = re.sub(r"^```(?:json)?|```$", "", (text or "").strip(), flags=re.M).strip()
    try:
        data = json.loads(cleaned)
    except Exception:
        start, end = cleaned.find("{"), cleaned.rfind("}")
        try:
            data = json.loads(cleaned[start : end + 1])
        except Exception:
            raise ApiError(502, "The AI returned an unreadable answer. Please try again.")
    if not isinstance(data, dict):
        raise ApiError(502, "The AI returned an unreadable answer. Please try again.")
    return data
