#!/bin/bash
set -eu

# Install script for generative_agents with OpenRouter support.
# Run from the repo root:  bash deploy/install.sh

REPO=$(cd "$(dirname "$0")/.." && pwd)
VENV="$REPO/.venv"
ENV_FILE="$REPO/.env"

echo "=== Generative Agents + OpenRouter setup ==="
echo "Repo: $REPO"

# --- Python venv ---
if [ ! -d "$VENV" ]; then
  python3 -m venv "$VENV"
fi
"$VENV/bin/pip" install --upgrade pip >/dev/null
"$VENV/bin/pip" install -r "$REPO/requirements-modern.txt"

# --- .env from example if not present ---
if [ ! -f "$ENV_FILE" ]; then
  cp "$REPO/deploy/generative-agents.env.example" "$ENV_FILE"
  chmod 600 "$ENV_FILE"
  echo "Created $ENV_FILE from example (edit it to set your OpenRouter API key)"
else
  echo ".env already exists, leaving it alone"
fi

# --- Django setup ---
cd "$REPO/environment/frontend_server"
"$VENV/bin/python" manage.py migrate --noinput
"$VENV/bin/python" manage.py collectstatic --noinput >/dev/null

# --- systemd units ---
echo "Installing systemd units..."
cp "$REPO/deploy/generative-agents-frontend.service" /etc/systemd/system/
cp "$REPO/deploy/generative-agents-simulation.service" /etc/systemd/system/
cp "$REPO/deploy/generative-agents-simulation.sh" /usr/local/sbin/
chmod 755 /usr/local/sbin/generative-agents-simulation.sh
systemctl daemon-reload
systemctl enable generative-agents-frontend generative-agents-simulation

echo ""
echo "=== Done ==="
echo "1. Edit $ENV_FILE and set your OpenRouter API key"
echo "2. systemctl start generative-agents-frontend generative-agents-simulation"
echo "3. Open http://<this-host>:8000/ in a browser"
echo ""
echo "To send commands to the simulation:"
echo "  printf 'run 1\n' > /run/generative-agents/commands"
