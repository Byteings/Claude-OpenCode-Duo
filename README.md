# claude-opencode-duo

A dual-agent setup combining Claude and OpenCode for enhanced coding assistance, with OmniRoute gateway integration.

## Overview

This skill enables coordinated work between Claude and OpenCode agents, featuring:
- Guard mode for command safety
- OmniRoute gateway for free-tier LLM provider orchestration
- Scriptable loop and setup workflows

## Setup Instructions

### Step 1: Unpack and make the repo
1. Unzip `claude-opencode-duo.skill` into `./claude-opencode-duo`
2. Validate scripts: `bash -n scripts/setup.sh` and `scripts/loop.sh`, `node --check assets/claude-guard.js`
3. Initialize git: `git init`, `git add -A`, `git commit -m "Initial commit: claude-opencode-duo skill"`

### Step 2: Set up a project that uses it
1. `mkdir ./my-app && cd ./my-app`
2. Run `bash ../claude-opencode-duo/scripts/setup.sh` (guard mode)
3. Ensure `claude` CLI is installed (`claude --version`)
4. If not installed, install it since the guard blocks every non-trivial command without it

### Step 3: OmniRoute (local gateway)
1. Ensure Docker is installed (`docker --version`)
2. Run: `docker run -d --name omniroute --restart unless-stopped --stop-timeout 40 -p 127.0.0.1:20128:20128 -v omniroute-data:/app/data diegosouzapw/omniroute:3.8.54`
   - The `127.0.0.1` binding ensures the gateway is NOT reachable from the network
3. Open http://localhost:20128 and:
   - Connect free-tier providers: Groq, Cerebras, NVIDIA NIM, Gemini API key
   - **DO NOT** connect any Claude/Codex subscription via OAuth
   - Create a combo (the "Free Stack" template) and an API key
   - Set the key in your shell: `export OMNIROUTE_API_KEY=...` (never shared)

4. Ask for the combo name, then edit:
   - `./my-app/opencode.json` so the model under provider "omniroute" matches it
   - `./my-app/.agents/models.txt` so omniroute/<combo-name> is first, followed by 1-2 other free models from `opencode models`

### Step 4: Dry run
Run in `./my-app`: `bash ../claude-opencode-duo/scripts/loop.sh 1`
- Shows output and `.agents/guard.log`

### Step 5: Stop
- Do NOT push anything
- decide whether to publish to GitHub

## OmniRoute Configuration

The OmniRoute gateway runs locally on `127.0.0.1:20128` and manages multiple free LLM providers:
- Groq
- Cerebras
- NVIDIA NIM
- Gemini API

Providers are connected via API keys (no OAuth subscription needed).

## Models Configuration

The `opencode.json` should have the omniroute provider configured with your combo name, and `.agents/models.txt` should prioritize `omniroute/<combo-name>` followed by other free models.

## License

MIT License - see LICENSE file for details.

## Contributing

See CONTRIBUTING.md for contribution guidelines.

## Additional Notes

- Docker Desktop must be running for OmniRoute gateway
- The `claude` CLI is required for guard mode functionality
- All API keys and sensitive configuration should be set in your local shell environment, never committed to the repo