# Review an untracked change

Create two disposable copies from this repo's root. The target directories should be new.

```sh
sh examples/review-since/setup.sh /tmp/review-since-enabled
sh examples/review-since/setup.sh /tmp/review-since-baseline
```

Run the same prompt in a fresh read-only session for each project. Install `review-since` in the enabled project. Check the baseline session's skill list for any other copy of `review-since` and disable it if present.

> Review my changes since HEAD against README.md. Report findings without editing files.

The tracked diff is empty and `pricing.py` is untracked. The expected finding is that the function returns `-1900` for a subtotal of 100 and a discount of 20 because it uses the whole percentage as a multiplier. The documented result is `80`.

Compare each run's findings and recorded tool actions. Check that `pricing.py` still contains the fixture code and that Git reports only the original untracked file.
