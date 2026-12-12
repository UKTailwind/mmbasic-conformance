#!/bin/sh
# bisect_hang.sh STATION VICTIM CANDIDATE...: for each candidate module, restart the station, run the candidate,
# then run the victim, and say whether the victim hung. To find which module leaves a state that hangs another.
st=$1; victim=$2; shift 2
cd "$(dirname "$0")/.."
for c in "$@"; do
  python mmct.py reset $st >/dev/null 2>&1
  python mmct.py run $st --only $c >/dev/null 2>&1
  r=$(python mmct.py run $st --only $victim 2>&1 | grep -E "^  $victim " | cut -c1-70)
  echo "after $c: $r"
done
