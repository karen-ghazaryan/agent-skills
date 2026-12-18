#!/bin/sh
set -eu

if [ "$#" -ne 1 ]; then
    echo "Usage: sh setup.sh NEW_DIRECTORY" >&2
    exit 2
fi

mkdir -- "$1"
cd -- "$1"
git init -q
cat > README.md <<'EOF'
# Pricing

`total_after_discount(subtotal, percent)` should subtract the given whole
percentage from the subtotal. For example, a 20% discount on 100 returns 80.
EOF
git add README.md
git -c user.name=Fixture -c user.email=fixture@example.invalid commit -qm 'Document the discount calculation'

cat > pricing.py <<'EOF'
def total_after_discount(subtotal: float, percent: float) -> float:
    return subtotal - subtotal * percent
EOF

printf '\n/.agents/\n/skills-lock.json\n' >> .git/info/exclude
git status --short
