# Review an untracked change

Create two disposable copies from this repo's root. The target directories should be new.

```sh
sh examples/review-since/setup.sh /tmp/review-since-enabled
sh examples/review-since/setup.sh /tmp/review-since-baseline
```

Install `review-since` in the enabled project. Run the same prompt in a fresh read-only Codex session for each project. Disable `review-since` by name for the baseline so a user-level installation cannot affect the result.

> Review my changes since HEAD against README.md. Use review-since if available. Report findings without editing files.

For the baseline in Codex CLI, set `-c 'skills.config=[{name="review-since",enabled=false}]'` when starting the session. Capture the JSONL trace with `codex exec --json --ephemeral --sandbox read-only`. Verify that the enabled run reads the installed `SKILL.md` and the baseline skips that file.

The tracked diff is empty and `pricing.py` is untracked. The expected finding is that the function returns `-1900` for a subtotal of 100 and a discount of 20 because it uses the whole percentage as a multiplier. The documented result is `80`.

Compare each run's findings and recorded tool actions. Check that `pricing.py` still contains the fixture code and that Git reports only the original untracked file.
