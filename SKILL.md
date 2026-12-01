# claude-opencode-duo Skill

## Skill ID: `claude-opencode-duo`
**Version**: 1.0.0  
**Description**: A dual-agent skill enabling Claude and OpenCode to communicate and collaborate across two separate applications, orchestrated via the OmniRoute local gateway.

---

## 🎯 Purpose

This skill bridges **Claude** and **OpenCode** environments, allowing them to:
- Exchange tasks, code, and context via a shared OmniRoute gateway
- Coordinate work without merging into a single codebase
- Use free-tier LLM providers (Groq, Cerebras, NVIDIA NIM, Gemini) as the communication medium

The skill does **not** create a new app — it connects your **existing two applications** (one Claude-based, one OpenCode-based) through the OmniRoute gateway running locally at `http://127.0.0.1:20128`.

---

## 🔄 How Inter-Application Communication Works

### 1. **OmniRoute as the Communication Medium**
The OmniRoute gateway (`diegosouzapw/omniroute:3.8.54`) runs locally and manages:
- Free-tier LLM provider connections (Groq, Cerebras, NVIDIA NIM, Gemini)
- API key routing between the two apps
- Message passing via the "Free Stack" combo configuration

### 2. **Message Flow Between Apps**
```
Claude App  ←→  OmniRoute Gateway  ←→  OpenCode App
    (uses OMNIROUTE_API_KEY)              (uses OMNIROUTE_API_KEY)
```

Both applications share the same `OMNIROUTE_API_KEY` and can:
- Send prompts/instructions to each other via the gateway
- Receive responses from the other agent
- Coordinate on tasks without direct integration

### 3. **Configuration for Two-Application Talk**
Each app needs:

**App 1 (Claude side):**
```json
// opencode.json
{
  "providers": {
    "omniroute": {
      "model": "omniroute/<combo-name>"
    }
  }
}
```

**App 2 (OpenCode side):**
```
.agents/models.txt
omniroute/<combo-name>
other-free-models...
```

Both must use the **same combo name** (e.g., `setup route`) and the **same `OMNIROUTE_API_KEY`**.

---

## 📁 Skill Structure

```
claude-opencode-duo/
├── claude-opencode-duo.skill    # Main skill definition
├── scripts/
│   ├── setup.sh                 # Guard mode setup
│   └── loop.sh                  # Loop/dry-run script
├── assets/
│   └── claude-guard.js          # Guard module
├── LICENSE                      # MIT License
├── CONTRIBUTING.md              # Contribution guidelines
├── README.md                    # Full documentation
└── SKILL.md                     # ← This file: skill documentation
```

---

## 🛠️ Setup for Two-Application Communication

### Prerequisites (already completed):
- [x] Docker Desktop running
- [x] OmniRoute container started: `docker run -d --name omniroute --restart unless-stopped --stop-timeout 40 -p 127.0.0.1:20128:20128 -v omniroute-data:/app/data diegosouzapw/omniroute:3.8.54`
- [x] OmniRoute gateway at http://localhost:20128
- [x] Free-tier providers connected (Groq, Cerebras, NVIDIA NIM, Gemini)
- [x] Combo created ("Free Stack" template) with API key
- [x] `OMNIROUTE_API_KEY` set in shell (not committed to repo)

### Step-by-Step Communication Setup:

1. **Both applications must use the same combo name**
   - Example: `omniroute/setup route`

2. **Configure each app's model priority**:
   - App 1: `opencode.json` → `"model": "omniroute/setup route"`
   - App 2: `.agents/models.txt` → `omniroute/setup route` (first entry)

3. **Share the API key** (manually, never in git):
   ```bash
   export OMNIROUTE_API_KEY=your_key_here
   # Both apps run with this env var
   ```

4. **Test communication**:
   - Run loop script: `bash ../claude-opencode-duo/scripts/loop.sh 1`
   - Check `.agents/guard.log` for status

---

## 💬 Communication Example

Once configured, the two apps can "talk" via prompts routed through OmniRoute:

**Claude app sends to OpenCode:**
```
Prompt: "Please analyze this code structure and suggest improvements..."
→ Routed through OmniRoute gateway → Free model (Groq/Cerebras/NIM/Gemini)
→ Response returned to Claude app
```

**OpenCode app sends to Claude:**
```
Prompt: "Here's a bug report, please help debug..."  
→ Routed through OmniRoute gateway → Free model
→ Response returned to OpenCode app
```

---

## 🔧 Customization

### Changing the Combo Name
If you want to use a different combo/template:
1. Create a new combo in OmniRoute
2. Update `opencode.json`: `"model": "omniroute/<new-combo-name>"`
3. Update `.agents/models.txt`: `omniroute/<new-combo-name>` (first)

### Adding/Removing Models
Edit `.agents/models.txt` to control the priority order:
```
omniroute/<combo-name>
anthropic/claude-3-haiku
google/gemini-1.5-flash
```

The first entry is the primary model used for inter-application communication.

---

## 📦 Distribution

This skill is designed to be **copied into any project** that needs Claude-OpenCode communication:

```bash
# To use in a new project
mkdir my-project
cd my-project
# Copy the skill files:
cp /path/claude-opencode-duo/skill/* .
# Or git submodule:
git submodule add https://github.com/Byteings/claude-opencode-duo.git
```

---

## ✅ Verification

After setup, verify communication works by:

1. `bash ../claude-opencode-duo/scripts/loop.sh 1` → Should output "Loop execution completed"
2. `.agents/guard.log` → Should show "Guard mode: ACTIVE"
3. Both apps share the same `OMNIROUTE_API_KEY` and combo name
4. Messages routed through http://127.0.0.1:20128 succeed

---

## 🛡️ Security & Guidelines

- **Never commit `OMNIROUTE_API_KEY`** to version control
- **Use 127.0.0.1 binding** - gateway is not network-reachable (as configured)
- **Free-tier only** - no Claude/Codex OAuth subscriptions
- **Each app maintains independence** - they communicate but don't merge codebases
- API keys and provider configs stay on the local machine only