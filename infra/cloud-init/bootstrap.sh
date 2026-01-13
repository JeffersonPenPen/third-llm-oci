#!/usr/bin/env bash
set -euo pipefail

REPO_URL="${git_repo_url}"
BRANCH="${git_branch}"
LLM_MODEL_ID="${llm_model_id}"

APP_DIR="/opt/ai-judge"
APP_REPO_DIR="$APP_DIR/repo"
APP_RUN_DIR="$APP_DIR/app"

log() { echo "[bootstrap] $*"; }

log "1) Installing OS packages"
if command -v dnf >/dev/null 2>&1; then
  dnf -y update
  dnf -y install git nginx python3 python3-pip python3-virtualenv curl
elif command -v yum >/dev/null 2>&1; then
  yum -y update
  yum -y install git nginx python3 python3-pip python3-virtualenv curl
elif command -v apt-get >/dev/null 2>&1; then
  apt-get update -y
  apt-get install -y git nginx python3 python3-venv python3-pip curl
else
  log "Unsupported package manager. Install deps manually."
  exit 1
fi

log "2) Install Ollama (LLM server) and start service"
# NOTE: this downloads from the internet. For offline builds, replace with your own artifact.
curl -fsSL https://ollama.com/install.sh | sh

systemctl enable ollama
systemctl restart ollama

log "3) Pull model on Ollama (placeholder)"
# Best-effort: do not fail bootstrap if pull fails (model might be too large for the chosen shape).
set +e
ollama pull "$LLM_MODEL_ID"
set -e

log "4) Prepare app directory"
mkdir -p "$APP_DIR"
cd "$APP_DIR"

if [ ! -d "$APP_REPO_DIR/.git" ]; then
  log "Cloning repo: $REPO_URL"
  git clone "$REPO_URL" "$APP_REPO_DIR"
fi

cd "$APP_REPO_DIR"
git fetch --all || true
git checkout "$BRANCH" || true
git pull || true

log "5) Copy app/ into runtime dir"
rm -rf "$APP_RUN_DIR"
mkdir -p "$APP_RUN_DIR"
cp -a "$APP_REPO_DIR/app/." "$APP_RUN_DIR/"

log "6) Create venv + install requirements"
python3 -m venv "$APP_DIR/.venv"
"$APP_DIR/.venv/bin/pip" install --upgrade pip
"$APP_DIR/.venv/bin/pip" install -r "$APP_RUN_DIR/requirements.txt"

log "7) Create .env (from .env.example if missing)"
if [ ! -f "$APP_DIR/.env" ]; then
  cp "$APP_REPO_DIR/.env.example" "$APP_DIR/.env"
  # Force OCI defaults for Ollama:
  sed -i 's|^LM_BASE_URL=.*|LM_BASE_URL=http://127.0.0.1:11434/v1|' "$APP_DIR/.env" || true
  sed -i "s|^MODEL_ID=.*|MODEL_ID=$LLM_MODEL_ID|" "$APP_DIR/.env" || true
fi

log "8) Install systemd service"
cp "$APP_REPO_DIR/ops/ai-judge.service" /etc/systemd/system/ai-judge.service
systemctl daemon-reload
systemctl enable ai-judge
systemctl restart ai-judge

log "9) Configure nginx reverse proxy"
cp "$APP_REPO_DIR/ops/nginx.conf" /etc/nginx/conf.d/ai-judge.conf

# Remove default server if present
rm -f /etc/nginx/conf.d/default.conf || true
rm -f /etc/nginx/sites-enabled/default || true

nginx -t
systemctl enable nginx
systemctl restart nginx

log "DONE. Access: http://<PUBLIC_IP>/  | health: http://<PUBLIC_IP>/health"
