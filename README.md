# agent-skills

Skills I use with coding agents such as Claude Code and Codex. Each skill is a folder with a `SKILL.md`, in the format both tools read.

## Skills

### Engineering

- [review-since](skills/review-since/SKILL.md) reviews changes since a commit, branch, or tag for correctness, repository standards, and spec compliance. It leaves the code untouched.

## Install

Copy or symlink a skill folder (for example `skills/review-since`) into the location your agent reads.

| Agent | Project | User (all projects) |
|---|---|---|
| Claude Code | `.claude/skills/<name>/` | `~/.claude/skills/<name>/` |
| Codex | `.agents/skills/<name>/` | `~/.agents/skills/<name>/` |

To use one copy for both agents in a project, put it in `.agents/skills/<name>/` and symlink `.claude/skills/<name>` to it.

To screen and install the reviewed version for a Codex project, run this from that project using [skill-pack](https://github.com/karen-ghazaryan/skill-pack).

```sh
/path/to/skill-pack/skill-pack \
  karen-ghazaryan/agent-skills@bf8c6c9fadf250c996f30dadede810b81e08262c \
  --skill review-since
```

Read the report and the skill instructions before approving the install.

## Example

Ask the agent to “Review my changes since `main`.” For a reproducible untracked-only case, use the [review fixture](examples/review-since/README.md).
