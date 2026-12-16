#!/bin/sh
set -eu
fifo=/run/generative-agents/commands
rm -f "$fifo"
mkfifo -m 600 "$fifo"
exec 3<>"$fifo"
printf '%s\n%s\n' \
  "${GENERATIVE_AGENTS_FORK:-base_the_ville_isabella_maria_klaus}" \
  "${GENERATIVE_AGENTS_SIM:-openrouter-$(date -u +%Y%m%d-%H%M%S)}" >&3
exec /opt/generative_agents/.venv/bin/python -u reverie.py <&3
