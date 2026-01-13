# Docker (optional)

This folder provides a minimal Docker setup for convenience.

## Quick start (LM Studio as backend)

- Start LM Studio locally (OpenAI-like API on http://127.0.0.1:6565/v1)
- From repo root:

  docker compose -f docker/docker-compose.yml up --build

- Open:
  - http://127.0.0.1:8080/ (via nginx)
  - or http://127.0.0.1:8000/ (direct app)

## With Ollama (optional)

- Enable the profile:

  docker compose -f docker/docker-compose.yml --profile ollama up --build

- Then set in compose:
  - LM_BASE_URL=http://ollama:11434/v1
  - MODEL_ID=<your model>

Note: pulling models may take time and requires enough disk/RAM.
