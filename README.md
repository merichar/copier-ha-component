# Copier Template: Home Assistant Component

Modern template for Home Assistant custom components using uv, pytest, ruff, and devcontainers.

## Quick Start

```bash
# Install prerequisites
curl -LsSf https://astral.sh/uv/install.sh | sh
uv tool install copier

# Generate your component
copier copy --trust gh:merichar/copier-ha-component your-component-name
```

Follow the prompts, then see your component's [DEVELOPMENT.md](template/DEVELOPMENT.md.jinja) for next steps.

---

## Features

- Modern Python tooling (uv, ruff, pytest)
- GitHub Actions CI/CD (tests, a current Home Assistant check, HACS validation, automated releases) and Dependabot
- Devcontainer support for VS Code, Emacs, Vim users
- Optional config flow for UI configuration
- Comprehensive development documentation
- An `AGENTS.md` with instructions for AI coding agents
- Editor-agnostic configuration
- Semantic commit structure

---

## Prerequisites

**uv (recommended):** Fast Python package manager

macOS/Linux:
```bash
curl -LsSf https://astral.sh/uv/install.sh | sh
```

Windows:
```powershell
powershell -c "irm https://astral.sh/uv/install.ps1 | iex"
```

> **Note:** pip users can substitute `uv pip` with `pip` in all commands.

**Copier:** Template engine

```bash
uv tool install copier
# or with pipx: pipx install copier
```

### Optional

**Docker:** For devcontainer or manual testing
- [Docker Desktop](https://www.docker.com/products/docker-desktop/) (macOS/Windows)
- [Docker Engine](https://docs.docker.com/engine/install/) (Linux)

**Your favorite editor**
- VS Code with Dev Containers extension (most common)
- Emacs with lsp-mode or eglot
- Vim/Neovim with LSP support

---

## Usage

Generate a new component:

```bash
copier copy --trust gh:merichar/copier-ha-component your-component-name
```

> **Note:** The `--trust` flag is required because the template uses tasks for git initialization and helpful setup messages.

You'll be asked:
- Component name (e.g., "Acme Thermostat")
- Author information
- Whether to include config flow (UI configuration)
- IoT class (how component communicates)
- License preference

---

## Set Up With an AI Agent

Copy this prompt into an AI coding agent that can run commands on your computer:

```text
Create a Home Assistant custom component from the copier-ha-component template.

1. Ask me for the component's name, what it connects to, my name, my email address
   and my GitHub username. Don't guess any of them.
2. Choose an integration_type and tell me why: local_polling, cloud_polling,
   local_push, cloud_push, assumed_state or none.
3. Install uv if it's missing. Then run this command with my answers filled in. It
   asks no questions, because --defaults answers the rest:

   uvx copier copy --trust --defaults \
     --data component_name="Acme Thermostat" \
     --data integration_type=local_polling \
     --data author_name="Andrew Carnegie" \
     --data author_email=ac00@example.com \
     --data git_username=ac00 \
     gh:merichar/copier-ha-component ha-acme-thermostat

   Name the folder ha- and the component's name in lowercase with hyphens.
4. Read AGENTS.md in the new folder and follow it. Set up the environment and run
   the tests.
5. Tell me what you made and what's left to write. Don't create a GitHub repository
   or push anything unless I ask.
```

`--trust` lets the template run its setup tasks: formatting the code, making the first commit and installing the commit hooks. They're listed under `_tasks` in [copier.yml](copier.yml).

---

## What You Get

```
your-component-name/
├── .github/
│   ├── dependabot.yml             # Weekly action updates
│   └── workflows/
│       ├── ci.yml                 # Lint (ruff + yamllint) + pytest + current HA check
│       ├── validate.yml           # Hassfest + HACS validation
│       └── release.yml            # Tag-triggered release
├── .devcontainer/
│   ├── devcontainer.json
│   └── docker-compose.yml
├── .editorconfig
├── .gitignore
├── .pre-commit-config.yaml
├── .yamllint
├── custom_components/
│   └── your_slug/
│       ├── __init__.py
│       ├── manifest.json
│       ├── const.py
│       ├── diagnostics.py         # Debug data export
│       ├── system_health.py       # System health info
│       ├── coordinator.py         # Data fetching (polling integrations only)
│       ├── config_flow.py         # UI configuration (if enabled)
│       └── strings.json           # Translations (if config flow enabled)
├── scripts/
│   ├── check_version.py
│   ├── scaffold.py                # Add platforms/features on-demand
│   ├── SCAFFOLD.md                # Scaffold documentation
│   └── scaffolds/                 # Templates for platforms
│       ├── entity.py.jinja          # Base entity class
│       ├── ENTITY_BASE_CLASS.md     # Base entity guide
│       ├── api.py.jinja             # API client
│       ├── application_credentials.py.jinja  # OAuth
│       ├── APPLICATION_CREDENTIALS_GUIDE.md  # OAuth guide
│       ├── services.yaml.jinja      # Custom services
│       ├── sensor.py.jinja          # Sensor platform
│       ├── binary_sensor.py.jinja   # Binary sensor
│       ├── switch.py.jinja          # Switch platform
│       └── ... (more platforms)
├── tests/
│   └── test_init.py
├── docker-compose.yml
├── hacs.json
├── AGENTS.md                      # Instructions for AI coding agents
├── LICENSE                        # MIT license (optional)
├── pyproject.toml
├── README.md
└── DEVELOPMENT.md
```

**Core files included:**
- Integration core: `__init__.py`, `manifest.json`, `const.py`
- Diagnostics: `diagnostics.py`, `system_health.py`
- Coordinator: `coordinator.py` (polling integrations only)
- Config flow: `config_flow.py`, `strings.json` (if enabled)

**Platforms added on-demand:**
After generation, add platforms using the scaffold script:
```bash
python scripts/scaffold.py sensor
python scripts/scaffold.py switch
python scripts/scaffold.py api        # If you need API communication
python scripts/scaffold.py entity     # If you want shared base class
```

**Available scaffolds:**
- Base: `entity` (shared base class for multi-platform integrations)
- Communication: `api`, `application_credentials` (OAuth)
- Features: `services` (custom actions)
- Platforms: `sensor`, `binary_sensor`, `switch`, `button`, `light`, `climate`, `cover`, `fan`, `lock`
- Automation: `device_trigger`, `device_action`, `device_condition`

See generated component's [scripts/SCAFFOLD.md](template/scripts/SCAFFOLD.md) for complete scaffold documentation.

---

## After Generation

Three development paths:

**A. Devcontainer (Recommended)**
- Open in VS Code, reopen in container

**B. Docker manually**
```bash
docker compose -f .devcontainer/docker-compose.yml up -d
docker compose -f .devcontainer/docker-compose.yml exec devcontainer bash
```

**C. Local Python**
```bash
uv venv && source .venv/bin/activate
uv pip install -e .[dev]
pytest
```

See generated component's [DEVELOPMENT.md](template/DEVELOPMENT.md.jinja) for complete details.

---

## Template Development

Want to modify or contribute to this template? See [DEVELOPMENT.md](DEVELOPMENT.md).

---

## Resources

- [Home Assistant Developer Docs](https://developers.home-assistant.io/)
- [Copier Documentation](https://copier.readthedocs.io/)
- [uv Documentation](https://docs.astral.sh/uv/)

---

## License

This project is licensed under the MIT License: See [LICENSE](LICENSE) file for details.
