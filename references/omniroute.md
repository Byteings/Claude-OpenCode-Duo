# OmniRoute (optional gateway for model fallback)

Source: https://github.com/ChrisCompton/omniroute (a fork of the upstream OmniRoute project; the README
links to diegosouzapw/OmniRoute and the npm package `omniroute`). Read from the README only; the code was NOT audited.

## What it is
A local OpenAI-compatible gateway (default http://localhost:20128/v1) that routes to 60+ providers with
automatic fallback chains ("combos"), multi-account round-robin, quota tracking and circuit breakers.
That is the right place to handle "this free model ran out, use the next one".

## Use it with opencode
1. Install from the upstream npm package or Docker image, pin a version, bind to localhost only:
   `npm install -g omniroute && omniroute`  (or the Docker command in its README).
2. Dashboard (http://localhost:20128): connect providers, create an API key, build a combo (the README
   has a "Free Stack" template).
3. Put the key in your shell: `export OMNIROUTE_API_KEY=...` (never commit it).
4. `assets/opencode.guard.json` already declares an `omniroute` provider with a model called `free-stack`.
   Rename that model to match your combo's real name. The dashboard's ACP Agents page can also generate an
   opencode.json for you.
5. Put `omniroute/<your-combo>` first in `.agents/models.txt`. loop.sh adds a second rotation layer on top.

## Safety notes (read before connecting accounts)
- It stores OAuth tokens / API keys for every provider you connect. Run it in Docker or a dedicated user,
  keep it on localhost, and do not expose the port.
- Prefer official API keys and free-tier API keys (Groq, Cerebras, NVIDIA NIM, Gemini API key, OpenRouter free).
- Its README advertises routing subscription OAuth (e.g. Claude Code, Codex) and "TLS / CLI fingerprint
  spoofing" to avoid account flagging. That is designed to look like the official client. It likely breaks the
  providers' terms and can get accounts banned. Do not connect a Claude subscription this way.
- "Unlimited" free tiers described in the README are the project's claims, not guarantees. They change.

## What it cannot do
It cannot raise Claude's own usage limits. Claude as reviewer is limited by Anthropic's plan/API quota
regardless of this skill. loop.sh pauses cleanly when Claude is limited, or uses a clearly labelled stand-in
reviewer model if REVIEWER_FALLBACK_MODEL is set.
