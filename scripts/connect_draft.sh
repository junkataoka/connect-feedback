#!/usr/bin/env bash
# connect_draft.sh — headless Connect self-feedback draft → draft PR for review.
#
# Gathers evidence from the LLM wiki (~/notes-md) since the last generated
# Connect, runs the `connect` agent spec through `copilot -p` (no tools; all
# evidence is inlined), writes generated_connects/<YYYY>-<q>-jun-connect[-date].md
# on branch connect-draft/<date>, and opens a draft PR on the personal account.
#
# Usage: scripts/connect_draft.sh [--since YYYY-MM-DD] [--dry-run] [--no-pr]
#   --dry-run  build the prompt only, print its size, write nothing
#   --no-pr    write + commit locally, skip push/PR
#
# Env: LLM_WIKI_ROOT (default ~/notes-md), COPILOT_BIN, CONNECT_MODEL,
#      GH_USER (default junkataoka), MAX_EVIDENCE_CHARS (default 200000)

set -euo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
WIKI="${LLM_WIKI_ROOT:-$HOME/notes-md}"
COPILOT="${COPILOT_BIN:-copilot}"
GH_USER="${GH_USER:-junkataoka}"
MAX_CHARS="${MAX_EVIDENCE_CHARS:-200000}"
SINCE=""; DRY=0; PR=1
while [ $# -gt 0 ]; do
  case "$1" in
    --since) SINCE="$2"; shift 2 ;;
    --dry-run) DRY=1; shift ;;
    --no-pr) PR=0; shift ;;
    *) echo "unknown arg: $1" >&2; exit 2 ;;
  esac
done
cd "$REPO"

today=$(date +%F)
if [ -z "$SINCE" ]; then
  # Period starts at the newest existing draft's "Generated:" date.
  last=$(grep -ho '^\*\*Generated:\*\* [0-9-]*' generated_connects/*.md 2>/dev/null | awk '{print $2}' | sort | tail -1 || true)
  SINCE=${last:-$(date -v-180d +%F)}
fi
year=$(date +%Y); month=$((10#$(date +%m))); q="q$(( (month - 1) / 3 + 1 ))"
out="generated_connects/${year}-${q}-jun-connect.md"
[ -e "$out" ] && out="generated_connects/${year}-${q}-jun-connect-${today}.md"
echo "[connect] period $SINCE → $today → $out"

# Evidence: wiki notes dated in the window (date from path, else mtime).
# Priority: meetings > curated sessions > worknotes > uncurated autosaves; newest first.
evidence=$(WIKI="$WIKI" SINCE="$SINCE" MAX="$MAX_CHARS" python3 - <<'PY'
import os, re, glob
from datetime import datetime
wiki, since, cap = os.environ['WIKI'], os.environ['SINCE'], int(os.environ['MAX'])
def date_of(rel, p):
    m = re.search(r'(\d{4})[-/](\d{2})[-/](\d{2})', rel)
    if m: return '-'.join(m.groups())
    m = re.search(r'(\d{4})/(\d{2})/', rel)
    if m: return f'{m.group(1)}-{m.group(2)}-28'
    return datetime.fromtimestamp(os.path.getmtime(p)).strftime('%Y-%m-%d')
files = []
for pat in ['meetings/**/*.md', 'sessions/*.md', 'worknotes/**/*.md']:
    for p in glob.glob(os.path.join(wiki, pat), recursive=True):
        rel = os.path.relpath(p, wiki)
        d = date_of(rel, p)
        if d < since or 'daily-digest' in rel: continue
        txt = open(p, errors='ignore').read()
        if re.search(r'^status:\s*archived', txt, re.M): continue
        if rel.startswith('meetings'): prio = 0
        elif rel.startswith('worknotes'): prio = 2
        else: prio = 3 if 'Curate or delete' in txt else 1
        files.append((prio, d, rel, txt))
# Within each priority tier, round-robin across months (newest first) so the
# whole half is represented, not just the last few weeks.
from itertools import zip_longest
from collections import defaultdict
ordered = []
for tier in sorted({f[0] for f in files}):
    by_month = defaultdict(list)
    for f in sorted((f for f in files if f[0] == tier), key=lambda x: x[1], reverse=True):
        by_month[f[1][:7]].append(f)
    months = [by_month[m] for m in sorted(by_month, reverse=True)]
    ordered += [f for row in zip_longest(*months) for f in row if f]
files = ordered
out, total = [], 0
for prio, d, rel, txt in files:
    chunk = f'\n\n===== {rel} ({d}) =====\n' + txt[:3500]
    if total + len(chunk) > cap: continue
    out.append(chunk); total += len(chunk)
print(f'<!-- {len(out)} of {len(files)} wiki files, {total} chars -->' + ''.join(out))
PY
)

prev=$(ls -t generated_connects/*.md 2>/dev/null | head -1 || true)
perspectives=$(cat received_perspectives/*.md 2>/dev/null || true)
prev_text=""; [ -n "$prev" ] && prev_text=$(cat "$prev")
prompt=$(cat <<EOF
You are running HEADLESS. You cannot ask questions or use tools. Follow the agent spec below in "reflection mode", with these overrides:
- WorkIQ is unavailable; the wiki evidence below replaces it. Say so in "Inputs consulted".
- Where evidence is missing (numbers, quotes, customer praise, coaching moments, outcomes), write an inline [TODO: what Jun must supply] instead of guessing. Never invent facts or numbers.
- Period: ${SINCE} → ${today}. Generated date: ${today}.
- Output ONLY the final markdown document (starting with "# Connect Self-Feedback"), no preamble, no code fences.

===== AGENT SPEC (.github/agents/connect.agent.md) =====
$(cat .github/agents/connect.agent.md)

===== GOALS (goals/jun.md) =====
$(cat goals/jun.md)

===== PREVIOUS CONNECT DRAFT (${prev:-none}) — for continuity; don't repeat its results as new =====
${prev_text}

===== RECEIVED PERSPECTIVES =====
${perspectives:-None available for this period. Ground section 2 in manager 1-1 notes and worknotes, and note the gap.}

===== WIKI EVIDENCE (meetings > curated sessions > worknotes > autosaves) =====
${evidence}
EOF
)
echo "[connect] prompt ${#prompt} chars ($(head -1 <<<"$evidence"))"
[ "$DRY" = 1 ] && exit 0

draft=$("$COPILOT" -p "$prompt" -s --no-custom-instructions ${CONNECT_MODEL:+--model "$CONNECT_MODEL"})
draft=$(printf '%s\n' "$draft" | sed -n '/^# Connect Self-Feedback/,$p')
[ -n "$draft" ] || { echo "[connect] empty/invalid model output" >&2; exit 1; }

branch="connect-draft/${today}"
start=$(git branch --show-current)
remote=$(git remote | head -1)   # this repo's remote is named "main", not "origin"
git fetch -q "$remote" main 2>/dev/null || true
git switch -q -c "$branch" "refs/remotes/$remote/main" 2>/dev/null || git switch -q -c "$branch"
printf '%s\n' "$draft" > "$out"
git add "$out"
git commit -q -m "Connect self-feedback draft ${SINCE}..${today}"
echo "[connect] committed $out on $branch"
if [ "$PR" = 0 ]; then git checkout -q "refs/heads/$start" 2>/dev/null || git checkout -q "$start"; git symbolic-ref HEAD "refs/heads/$start"; exit 0; fi

GH_TOKEN=$(gh auth token --user "$GH_USER"); export GH_TOKEN
git -c credential.helper= -c 'credential.https://github.com.helper=!gh auth git-credential' push -q -u "$remote" "$branch"
todos=$(grep -o '\[TODO:[^]]*\]' "$out" | sed 's/^/- [ ] /' || true)
body=$(cat <<EOF
Automated Connect self-feedback draft for **${SINCE} → ${today}**, generated by \`scripts/connect_draft.sh\` from the LLM wiki (WorkIQ not used).

**Review checklist**
- [ ] Every claim is true and attributable to me
- [ ] Numbers verified (preliminary results flagged as such)
- [ ] Section 2 names a real setback
- [ ] Received Perspectives added if available (\`received_perspectives/\`)

**Gaps to fill**
${todos:-_none flagged_}

Edit on this branch, then paste into Connect and merge (or close).
EOF
)
gh pr create -R "$GH_USER/connect-feedback" --draft --base main --head "$branch" \
  --title "Connect draft: ${SINCE} → ${today}" --body "$body"
git checkout -q "$start" 2>/dev/null; git symbolic-ref HEAD "refs/heads/$start"
