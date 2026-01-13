from fastapi import FastAPI, HTTPException
from fastapi.staticfiles import StaticFiles
from pydantic import BaseModel
import requests
import time
import os

# LLM server (OpenAI-compatible). Local dev: LM Studio. OCI: Ollama (recommended).
LM_BASE_URL = os.getenv("LM_BASE_URL", "http://127.0.0.1:6565/v1")
MODEL_ID = os.getenv("MODEL_ID", "qwen3-8b-hivemind")
JUDGE_SYSTEM_PROMPT = os.getenv("JUDGE_SYSTEM_PROMPT", "You are a helpful assistant.")

app = FastAPI()

class AskReq(BaseModel):
    prompt: str
    temperature: float = 0.7
    max_tokens: int = 512

# --- API primeiro (para não ser "capturada" pelo StaticFiles) ---

@app.get("/health")
def health():
    return {"ok": True, "lm_base_url": LM_BASE_URL, "model": MODEL_ID}

@app.post("/api/ask")
def ask(req: AskReq):
    t0 = time.time()

    payload = {
        "model": MODEL_ID,
        "messages": [
            {"role": "system", "content": JUDGE_SYSTEM_PROMPT},
            {"role": "user", "content": req.prompt}
        ],
        "temperature": req.temperature,
        "max_tokens": req.max_tokens,
        "stream": False
    }

    try:
        r = requests.post(
            f"{LM_BASE_URL}/chat/completions",
            json=payload,
            timeout=300
        )
        r.raise_for_status()
        data = r.json()

        text = data["choices"][0]["message"]["content"]
        latency = round(time.time() - t0, 3)

        return {"text": text, "latency_s": latency, "model": MODEL_ID}

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# --- Static UI por último ---
app.mount("/", StaticFiles(directory="web", html=True), name="web")
