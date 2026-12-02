# claude-opencode-duo
Claude (reviewer) and opencode (builder) build apps together through shared files.
Guard mode lets opencode run any command, with each one checked by a denylist and by Claude first.
Free-model rotation keeps the builder going when one model runs out. Optional OmniRoute gateway notes in references/.

Install: clone into `~/.claude/skills/claude-opencode-duo`, or zip as `.skill` and upload in Claude settings.
Use: `bash scripts/setup.sh` in your project, edit `.agents/models.txt`, then `bash scripts/loop.sh 6`.
Read SKILL.md for what the guard can and cannot guarantee. Run in a container/VM for untrusted code.
