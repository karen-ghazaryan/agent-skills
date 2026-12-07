# agent-skills

Skills I use with coding agents such as Claude Code and Codex. Each skill is a folder with a `SKILL.md`, in the format both tools read.

## Skills

### Engineering

- [review-since](engineering/review-since/SKILL.md): read-only review of changes since a commit, branch, or tag, on three axes: correctness, the repo's standards, and the spec.

## Install

Copy or symlink a skill folder (for example `engineering/review-since`) into the location your agent reads:

| Agent | Project | User (all projects) |
|---|---|---|
| Claude Code | `.claude/skills/<name>/` | `~/.claude/skills/<name>/` |
| Codex | `.agents/skills/<name>/` | `~/.agents/skills/<name>/` |

To use one copy for both agents in a project, put it in `.agents/skills/<name>/` and symlink `.claude/skills/<name>` to it.
