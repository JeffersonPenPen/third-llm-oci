# AI Judge (OCI-ready, Git-only IaC)

> Portuguese version: **README.pt.md**

This repository contains a complete, reproducible "OCI-ready" version of the AI Judge project,
with **placeholders only** (no OCI secrets). It is designed to be evaluated from Git alone.

## What this is

- **AI Judge (FastAPI/Uvicorn)**: receives a prompt, calls an LLM endpoint, and returns a structured report.
- **UI**: static HTML in two languages:
  - PT-BR: `/` (index.html)
  - EN: `/indexus.html` (indexus.html)

## One simple architecture (recommended)

Single OCI Compute VM running:

- **Ollama** (LLM server; replaces LM Studio in OCI) -> `http://127.0.0.1:11434/v1`
- **AI Judge** (Uvicorn/FastAPI) -> `127.0.0.1:8000`
- **Nginx** (reverse proxy) -> exposes `80` (and optionally `443`)
- **systemd** keeps the backend service running

Flow:
User -> Nginx (80/443) -> FastAPI (8000) -> LLM server (Ollama/LM Studio)

## What was used during development (reference)

Local development/tested with:
- **LM Studio** exposing an OpenAI-compatible API (example: `http://127.0.0.1:6565/v1`)
- Example model used locally: `qwen3-8b-hivemind` (can be changed)

OCI target (recommended):
- **Ollama** + a model you choose (example placeholder: `qwen2.5:14b`)

Important:
- This project is **model-agnostic**. The model is configured via environment variables.

## Repository contents (what is versioned)

- `app/` (server.py + web UI + requirements.txt)
- `infra/terraform/` (VCN/Subnet/NSG/Compute/Outputs) using placeholders
- `infra/cloud-init/bootstrap.sh` (bootstraps the VM)
- `ops/` (systemd service + nginx config)
- `.env.example` (no secrets), `.gitignore`, docs

## Security

This repo uses placeholders for all OCI identifiers and secrets.
Do NOT commit:
- `.env` (real)
- `*.pem` / private keys
- `terraform.tfvars`

Use `infra/terraform/terraform.tfvars.example` as a template and create your local `terraform.tfvars`.

## Run locally (Windows)

Prereqs:
- Python 3
- LM Studio running (OpenAI-like endpoint)

Steps:
1) `cd app`
2) create venv + install deps:
   - `py -m venv .venv`
   - `.venv\Scripts\activate`
   - `pip install -r requirements.txt`
3) set env vars (optional) and run:
   - `set LM_BASE_URL=http://127.0.0.1:6565/v1`
   - `set MODEL_ID=qwen3-8b-hivemind`
   - `uvicorn server:app --host 127.0.0.1 --port 8000`
4) open:
   - `http://127.0.0.1:8000/` (PT-BR)
   - `http://127.0.0.1:8000/indexus.html` (EN)

## OCI (IaC is in Git; placeholders)

When you decide to actually run it:

1) Copy:
   - `infra/terraform/terraform.tfvars.example` -> `infra/terraform/terraform.tfvars`
2) Fill your real OCI values locally (do not commit)
3) Apply:
   - `cd infra/terraform`
   - `terraform init`
   - `terraform plan`
   - `terraform apply`

Outputs:
- public IP
- URL

## Docker (optional)

A minimal Docker setup is included for convenience:
- `docker/Dockerfile` (AI Judge app)
- `docker/docker-compose.yml` (app + optional ollama + nginx)

Notes:
- Docker does NOT embed OCI secrets.
- You can run the app container against LM Studio or Ollama by setting `LM_BASE_URL`.

## Evidence for ACE (Git-only)

- Public repo link
- Release/tag (example): `v1.0-oci-demo`
- Clear README + IaC structure with placeholders
