#!/bin/bash
# iammeek — push to GitHub
# Run: bash push.sh

set -e  # Exit immediately on any error

DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$DIR"

# Load token from .env (never committed)
if [ -f "$DIR/.env" ]; then
  export $(grep -v '^#' "$DIR/.env" | xargs)
fi

if [ -z "$GITHUB_TOKEN" ]; then
  echo "❌ Error: GITHUB_TOKEN not found. Check that .env exists in $DIR"
  exit 1
fi

REMOTE="https://dvs-dnl:${GITHUB_TOKEN}@github.com/dvs-dnl/iammeek.git"

if [ ! -d ".git" ]; then
  git init
  git branch -M main
  git remote add origin "$REMOTE"
  echo "Git initialized."
else
  git remote set-url origin "$REMOTE"
fi

git config user.name "Daniel Davis"
git config user.email "dvs.dnl@gmail.com"

git add .

if git diff --cached --quiet; then
  echo "Nothing new to push — everything is up to date."
  exit 0
fi

MSG="Update $(date '+%Y-%m-%d %H:%M')"
git commit -m "$MSG"

git pull origin main --rebase --no-edit 2>/dev/null || true

if git push -u origin main; then
  echo ""
  echo "✓ Pushed to github.com/dvs-dnl/iammeek"
else
  echo ""
  echo "❌ Push failed. Check the error above."
  exit 1
fi
