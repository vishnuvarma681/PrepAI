"""Run once:  python agents/create_agents.py   (after `az login` and setting env vars)."""
import os
import pathlib

from azure.ai.projects import AIProjectClient
from azure.ai.projects.models import PromptAgentDefinition
from azure.identity import DefaultAzureCredential

HERE = pathlib.Path(__file__).parent
AGENTS = {
    os.environ.get("AGENT_ATS_NAME", "prepai-ats"): "agent1_ats.md",
    os.environ.get("AGENT_RESUME_NAME", "prepai-resume"): "agent2_resume.md",
}

with DefaultAzureCredential() as cred, AIProjectClient(
    endpoint="https://bhagyashrees100224-8281-resource.services.ai.azure.com/api/projects/bhagyashrees100224-8281", credential=cred
) as project:
    for name, file in AGENTS.items():
        v = project.agents.create_version(
            agent_name=name,
            definition=PromptAgentDefinition(
                model="gpt-5.4-pro-1",
                instructions=(HERE / file).read_text(encoding="utf-8"),
            ),
        )
        print(f"Created {v.name} version {v.version}")
