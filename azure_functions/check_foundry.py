import json, logging, os, time

logging.basicConfig(level=logging.INFO)
os.environ.update(json.load(open("local.settings.json"))["Values"])
from services import foundry_service

t = time.time()
try:
    print(foundry_service.run_agent(os.environ["AGENT_ATS_NAME"], "<RESUME>Python developer</RESUME>"))
finally:
    print(f"took {time.time() - t:.1f}s")