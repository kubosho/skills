#!/usr/bin/env bash
# Usage: check-rebuild.sh <base> <old-head> <new-head>
# Arguments are git revisions. In a jj repository, pass commit ids.
set -euo pipefail

if [ $# -ne 3 ]; then
  echo "usage: $0 <base> <old-head> <new-head>" >&2
  exit 2
fi
base=$1 old=$2 new=$3

sum_numstat() {
  awk '$1 != "-" { a += $1; d += $2 } END { printf "%d %d\n", a, d }'
}

status=0

if git diff --quiet "$old" "$new"; then
  echo "tree: $new matches $old"
else
  echo "FAIL tree: $new differs from $old"
  git diff --stat "$old" "$new"
  status=1
fi

read -r net_add net_del < <(git diff --numstat "$base" "$new" | sum_numstat)

total_add=0 total_del=0
for c in $(git rev-list --reverse --first-parent "$base..$new"); do
  read -r a d < <(git diff --numstat "$c^" "$c" | sum_numstat)
  printf '%s +%d -%d %s\n' "$(git rev-parse --short "$c")" "$a" "$d" "$(git log -1 --format=%s "$c")"
  total_add=$((total_add + a))
  total_del=$((total_del + d))
done

churn_add=$((total_add - net_add))
churn_del=$((total_del - net_del))
echo "net: +$net_add -$net_del  commits: +$total_add -$total_del"
if [ "$churn_add" -ne 0 ] || [ "$churn_del" -ne 0 ]; then
  echo "FAIL churn: commits add $churn_add and remove $churn_del lines that the net diff does not"
  status=1
else
  echo "churn: 0"
fi

exit "$status"
