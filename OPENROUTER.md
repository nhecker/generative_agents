# OpenRouter Deployment

This installation uses [OpenRouter](https://openrouter.ai)'s OpenAI-compatible API
for chat and embeddings. Legacy `Completion.create` calls are translated to chat
completion calls because OpenRouter does not expose the retired OpenAI completion
models used by the original code.

## Quick Start

```bash
# 1. Clone the repo
git clone https://github.com/nhecker/generative_agents.git
cd generative_agents

# 2. Switch to the OpenRouter branch
git checkout openrouter-install

# 3. Install Python dependencies
python3 -m venv .venv
.venv/bin/pip install -r requirements-modern.txt

# 4. Configure your OpenRouter API key
cp deploy/generative-agents.env.example .env
chmod 600 .env
# Edit .env and set OPENROUTER_API_KEY to your real key

# 5. Set up Django (migrations + static files)
cd environment/frontend_server
../../.venv/bin/python manage.py migrate --noinput
../../.venv/bin/python manage.py collectstatic --noinput
cd ../..

# 6. (Optional) Install systemd services
sudo bash deploy/install.sh
sudo systemctl start generative-agents-frontend generative-agents-simulation

# Or just run them manually:
#   .venv/bin/gunicorn --workers 2 --bind 0.0.0.0:8000 frontend_server.wsgi:application
#     (from environment/frontend_server/)
#   .venv/bin/python reverie.py
#     (from reverie/backend_server/, interactive CLI)
```

Open `http://localhost:8000/` in a browser.

## Configuration

All configuration lives in `.env` (copied from `deploy/generative-agents.env.example`):

| Variable | Default | Purpose |
|---|---|---|
| `OPENROUTER_API_KEY` | *(required)* | Your OpenRouter API key |
| `OPENROUTER_API_BASE` | `https://openrouter.ai/api/v1` | OpenRouter endpoint |
| `OPENROUTER_CHAT_MODEL` | `openai/gpt-4o-mini` | Model for chat/reasoning calls |
| `OPENROUTER_REASONING_MODEL` | `openai/gpt-4o-mini` | Model for GPT-4-style calls |
| `OPENROUTER_EMBEDDING_MODEL` | `openai/text-embedding-3-small` | Embedding model (1536-dim, matches original) |
| `DJANGO_SECRET_KEY` | *(auto-generated)* | Django secret key; set for shared deployments |
| `GENERATIVE_AGENTS_FORK` | `base_the_ville_isabella_maria_klaus` | Base simulation to fork from |
| `GENERATIVE_AGENTS_SIM` | `openrouter-<timestamp>` | Name for the forked simulation |

`text-embedding-3-small` is used because its 1536 dimensions match the original
`text-embedding-ada-002` vectors in bundled simulations.

## Files Touched Outside the Repo

The `deploy/install.sh` script copies these into system locations:

| System path | Repo source |
|---|---|
| `/etc/systemd/system/generative-agents-frontend.service` | `deploy/generative-agents-frontend.service` |
| `/etc/systemd/system/generative-agents-simulation.service` | `deploy/generative-agents-simulation.service` |
| `/usr/local/sbin/generative-agents-simulation.sh` | `deploy/generative-agents-simulation.sh` |

The `.env` file stays in the repo root and is git-ignored.

## Services

```sh
systemctl status generative-agents-frontend generative-agents-simulation
journalctl -fu generative-agents-frontend
journalctl -fu generative-agents-simulation
```

The web environment (gunicorn) listens on `0.0.0.0:8000`.
The simulation "server" is an interactive CLI, not a TCP listener. It exchanges
JSON with the web environment through `environment/frontend_server/{storage,temp_storage}`.

### Sending commands to the simulation

The simulation runs under systemd and reads commands from a FIFO:

```sh
printf 'print current time\n' > /run/generative-agents/commands
printf 'run 1\n'         > /run/generative-agents/commands   # advance 1 step
printf 'run 10\n'        > /run/generative-agents/commands   # advance 10 steps
printf 'save\n'          > /run/generative-agents/commands   # save simulation state
printf 'exit\n'          > /run/generative-agents/commands   # stop the simulation
```

At startup it forks `base_the_ville_isabella_maria_klaus` into a timestamped
`openrouter-*` simulation. Override `GENERATIVE_AGENTS_FORK` and `GENERATIVE_AGENTS_SIM`
in `.env` if a stable name or another base simulation is desired.

After changing the API key or model settings:

```sh
systemctl restart generative-agents-simulation
```

## Patch Summary

- **`gpt_structure.py`**: All OpenAI calls (`ChatCompletion`, `Completion`, `Embedding`)
  routed through OpenRouter via `openai.api_base`. Model names are env-configurable
  instead of hardcoded. Legacy `Completion.create` calls are rewritten as chat completions.
- **`settings/base.py` & `settings/local.py`**: `ALLOWED_HOSTS` updated;
  `SECRET_KEY` is now env-driven with a random development fallback;
  WhiteNoise middleware added for static file serving.
- **`urls.py`**: `django.conf.urls.url` → `django.urls.re_path` (Django 5.x compatible).
- **`views.py`**: `staticfiles` template tag → `static` (Django 5.x compatible).
- **Templates**: `{% load staticfiles %}` → `{% load static %}` everywhere.
- **`utils.py`**: OpenRouter config variables read from environment.
- **`requirements-modern.txt`**: Pinned compatible versions for Python 3.13 / Django 5.2.
