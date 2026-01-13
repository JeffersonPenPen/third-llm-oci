# AI Judge (OCI-ready, tudo no Git)

Este repositório entrega **tudo versionado** (sem segredos):
- App (FastAPI + UI PT/EN)
- Infra como código (Terraform) **com placeholders**
- Bootstrap (cloud-init) para subir o stack na VM
- Operação (systemd + nginx)
- `.env.example`

## 1) Arquitetura (uma opção só, simples)
- **1 VM no OCI**
  - **Ollama** (substitui LM Studio no OCI) -> endpoint OpenAI-like em `http://127.0.0.1:11434/v1`
  - **AI Judge** (FastAPI/Uvicorn) -> `127.0.0.1:8000`
  - **Nginx** -> expõe `80` (e `443` se você quiser TLS depois)

Fluxo:
User -> Nginx (80/443) -> Uvicorn/FastAPI (8000) -> Ollama (11434)

## 2) O que vai para o Git
- `app/` (server.py + web/index.html + web/indexus.html + requirements.txt)
- `infra/terraform/` (VCN/Subnet/NSG/Compute/Outputs) com placeholders
- `infra/cloud-init/bootstrap.sh` (instala deps, sobe tudo)
- `ops/` (systemd + nginx)
- `.env.example`, `.gitignore`, `README.md`

## 3) Segurança (importante)
- Este repo usa **placeholders** para OCIDs, chaves e fingerprints.
- Você cria `terraform.tfvars` localmente (NÃO versionar).
- Nunca suba `.pem`, `.env` real, ou `terraform.tfvars`.

## 4) Rodar local (Windows)
Pré-requisitos:
- Python 3
- LM Studio rodando com API OpenAI-like (ex: `http://127.0.0.1:6565/v1`)

Passos:
1) `cd app`
2) criar venv e instalar deps:
   - `py -m venv .venv`
   - `.venv\Scripts\activate`
   - `pip install -r requirements.txt`
3) setar env vars (opcional) e rodar:
   - `set LM_BASE_URL=http://127.0.0.1:6565/v1`
   - `set MODEL_ID=qwen3-8b-hivemind`
   - `uvicorn server:app --host 127.0.0.1 --port 8000`
4) abrir:
   - `http://127.0.0.1:8000/` (PT)
   - `http://127.0.0.1:8000/indexus.html` (EN)

## 5) OCI (infra no Git com placeholders)
### 5.1) Preparar secrets localmente (NÃO versionar)
- Copie: `infra/terraform/terraform.tfvars.example` -> `infra/terraform/terraform.tfvars`
- Preencha com seus dados reais do OCI.

### 5.2) Terraform apply (quando você for executar de verdade)
1) `cd infra/terraform`
2) `terraform init`
3) `terraform plan`
4) `terraform apply`

Saídas:
- `public_ip`
- `url`

## 6) Bootstrap (o que a VM faz sozinha)
O cloud-init (`infra/cloud-init/bootstrap.sh`) faz:
- instala git, nginx, python, e **ollama**
- clona o repo (placeholder: `git_repo_url`)
- cria venv e instala requirements
- cria `/opt/ai-judge/.env` a partir de `.env.example`
- instala `ai-judge.service` (systemd) e inicia
- configura nginx para publicar na porta 80

## 7) Evidência para ACE (somente Git)
- Link do repo público
- Tag/Release (ex: `v1.0-oci-demo`)
- README claro (este)
- Infra como código com placeholders (Terraform + cloud-init)

---

## Nota (versão em inglês)

A versão principal para avaliação internacional está em **README.md**.

## O que foi usado localmente (referência)

- **LM Studio** com API compatível com OpenAI (exemplo: `http://127.0.0.1:6565/v1`)
- Exemplo de modelo usado localmente: `qwen3-8b-hivemind` (trocável por env var)

No OCI (recomendado):
- **Ollama** (substitui LM Studio no OCI) + modelo configurável (placeholder: `qwen2.5:14b`)

## Docker (opcional)

Incluímos uma pasta `docker/` com:
- `Dockerfile` (AI Judge)
- `docker-compose.yml` (app + opcional ollama + nginx)

O uso de Docker é opcional e não altera o fluxo principal (Git-only IaC).
