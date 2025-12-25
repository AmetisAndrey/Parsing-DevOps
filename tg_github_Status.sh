#!/usr/bin/env bash
set -euo pipefail

O="${1:-AmetisAndrey}"
R="${2:-VersingGIT}"
B="${3:-main}"
WF="${4:-}"

: "${TELEGRAM_BOT_TOKEN:?}"
: "${TELEGRAM_CHAT_ID:?}"

repo="https://github.com/$O/$R"
repo_git="$repo.git"
UA="Mozilla/5.0"

tag="$(GIT_TERMINAL_PROMPT=0 git ls-remote --tags --refs --sort=-v:refname "$repo_git" 2>/dev/null \
  | head -n1 | sed 's#.*refs/tags/##' || true)"

ci="unknown"
if [[ -n "$WF" ]]; then
  badge="$repo/actions/workflows/$WF/badge.svg?branch=$B"
  svg="$(curl -fsSL -A "$UA" "$badge" 2>/dev/null || true)"
  ci="$(grep -Eio 'passing|failing|cancelled|skipped|error' <<<"$svg" | head -n1 || true)"
  [[ -z "$ci" ]] && ci="unknown"
fi

msg="<b>Repo:</b> <a href=\"$repo\">$O/$R</a>
<b>Version:</b> <code>${tag:-n/a}</code>
<b>CI:</b> <code>$ci</code>"

curl -fsS "https://api.telegram.org/bot$TELEGRAM_BOT_TOKEN/sendMessage" \
  -d chat_id="$TELEGRAM_CHAT_ID" -d parse_mode=HTML -d disable_web_page_preview=true \
  --data-urlencode "text=$msg" >/dev/null
