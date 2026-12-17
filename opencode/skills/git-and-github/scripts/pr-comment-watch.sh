#!/usr/bin/env bash
# pr-comment-watch.sh — watch a PR for new comments and reviews.
#
# Polls the PR every PR_WATCH_INTERVAL seconds and EXITS AS SOON as an
# unseen comment/review appears, printing it to stdout. Agent harnesses
# surface background job completion to the active session, so exiting is how
# the comment gets surfaced mid-session.
#
# Sources: issue comments, inline review comments, and review submissions
# (this is where Copilot's summary lands).
#
# Comments authored by the invoking user are recorded as seen but never
# reported — replies we post ourselves must not wake the watcher.
#
# usage: pr-comment-watch.sh <owner/repo> <pr-number> [--reset]
#
# exit 0  : new activity printed, or PR closed/merged, or time cap reached
# exit 64 : bad usage
# exit 65 : PR not reachable

set -uo pipefail

POLL_INTERVAL="${PR_WATCH_INTERVAL:-30}"
MAX_SECONDS="${PR_WATCH_MAX_SECONDS:-7200}" # 2 hour cap
STATE_DIR="${PR_WATCH_STATE_DIR:-${XDG_CACHE_HOME:-$HOME/.cache}/pr-watch}"

REPO="${1:-}"
PR="${2:-}"
RESET="${3:-}"

if [ -z "$REPO" ] || [ -z "$PR" ]; then
  echo "usage: $0 <owner/repo> <pr-number> [--reset]" >&2
  exit 64
fi

mkdir -p "$STATE_DIR"
STATE_FILE="$STATE_DIR/$(echo "$REPO" | tr '/' '-')-$PR.seen"
[ "$RESET" = "--reset" ] && rm -f "$STATE_FILE"

ME="$(gh api user --jq .login 2>/dev/null)"
[ -n "$ME" ] || ME="__unknown__"

if ! gh api "repos/$REPO/pulls/$PR" --jq .number >/dev/null 2>&1; then
  echo "PR_WATCH_ERROR cannot reach $REPO#$PR" >&2
  exit 65
fi

# One tab-separated record per comment: key, author, timestamp, location, body.
snapshot() {
  gh api "repos/$REPO/issues/$PR/comments" --paginate --jq \
    '.[] | "ic-\(.id)\t\(.user.login)\t\(.created_at)\tconversation\t\(.body | gsub("[\r\n]+"; " ") | .[0:500])"' 2>/dev/null
  gh api "repos/$REPO/pulls/$PR/comments" --paginate --jq \
    '.[] | "rc-\(.id)\t\(.user.login)\t\(.created_at)\t\(.path):\(.line // .original_line // 0)\t\(.body | gsub("[\r\n]+"; " ") | .[0:500])"' 2>/dev/null
  gh api "repos/$REPO/pulls/$PR/reviews" --paginate --jq \
    '.[] | select((.body | length) > 0 or .state == "CHANGES_REQUESTED") | "rv-\(.id)\t\(.user.login)\t\(.submitted_at)\treview:\(.state)\t\(.body | gsub("[\r\n]+"; " ") | .[0:500])"' 2>/dev/null
}

report() {
  local count
  count="$(wc -l <"$1" | tr -d ' ')"
  echo "PR_WATCH_NEW $REPO#$PR $count new item(s)"
  echo
  while IFS=$'\t' read -r key author created loc body; do
    echo "--- $author | $created | $loc | $key"
    echo "$body"
    echo
  done <"$1"
  echo "PR: $(gh api "repos/$REPO/pulls/$PR" --jq .html_url 2>/dev/null)"
}

TMP_SNAP="$(mktemp)"
TMP_NEW="$(mktemp)"
trap 'rm -f "$TMP_SNAP" "$TMP_NEW" "$TMP_SNAP.keys"' EXIT

# First run establishes the baseline silently. The agent reports pre-existing
# comments itself before launching the watcher, so replaying them here would
# only duplicate that.
if [ ! -f "$STATE_FILE" ]; then
  snapshot | cut -f1 | sort -u >"$STATE_FILE"
  echo "PR_WATCH_BASELINE $REPO#$PR $(wc -l <"$STATE_FILE" | tr -d ' ') existing item(s) marked seen" >&2
fi

ELAPSED=0
while [ "$ELAPSED" -lt "$MAX_SECONDS" ]; do
  sleep "$POLL_INTERVAL"
  ELAPSED=$((ELAPSED + POLL_INTERVAL))

  STATE="$(gh api "repos/$REPO/pulls/$PR" --jq '"\(.state) \(.merged)"' 2>/dev/null)"
  case "$STATE" in
  "closed true")
    echo "PR_WATCH_DONE $REPO#$PR merged — watcher stopping"
    exit 0
    ;;
  "closed false")
    echo "PR_WATCH_DONE $REPO#$PR closed without merge — watcher stopping"
    exit 0
    ;;
  esac

  snapshot >"$TMP_SNAP"
  # A transient API failure yields an empty snapshot; skip rather than
  # treating everything as new on the next successful poll.
  [ -s "$TMP_SNAP" ] || continue

  # Keyed on FILENAME, not NR==FNR: a PR with no comments at baseline leaves
  # an empty state file, which awk skips entirely, and NR==FNR would then
  # mistake the snapshot itself for the seen-list.
  awk -F'\t' -v me="$ME" -v statefile="$STATE_FILE" '
    FILENAME == statefile { seen[$0] = 1; next }
    !($1 in seen) && $2 != me
  ' "$STATE_FILE" "$TMP_SNAP" >"$TMP_NEW"

  # Record every key seen this poll, including our own comments, so they
  # never surface later. Merge via a temp file — sort must not write the
  # file it is still reading.
  cut -f1 "$TMP_SNAP" | cat - "$STATE_FILE" | sort -u >"$TMP_SNAP.keys" &&
    mv "$TMP_SNAP.keys" "$STATE_FILE"

  if [ -s "$TMP_NEW" ]; then
    report "$TMP_NEW"
    exit 0
  fi
done

echo "PR_WATCH_TIMEOUT $REPO#$PR no new comments in ${MAX_SECONDS}s — watcher stopping"
exit 0
