#!/usr/bin/env bash
# Erdős #341 replay — durable build + sorry/axiom check (cores 0-3, nice, timeout 4h).
set -uo pipefail
REPO=/opt/mathmining/replay-341
cd "$REPO" || { echo "cd $REPO failed"; exit 1; }
export ELAN_HOME=/opt/mathmining/lean/elan
export PATH="$ELAN_HOME/bin:/opt/mathmining/lean/bin:$PATH"
LOG="$REPO/bridge_check.log"
{
  echo "===== bridge_check $(date -u +%Y-%m-%dT%H:%M:%SZ) ====="
  echo "[build] taskset -c 0-3 nice -n 10 timeout 14400 lake build"
  taskset -c 0-3 nice -n 10 timeout 14400 lake build 2>&1 | tail -40
  echo "[build rc] ${PIPESTATUS[0]}"
  echo "[sorry-grep] vendored+bridge sources (expect none)"
  grep -rnE "(^|[^_])sorry([^_]|$)" src/Erdos341Bridge.lean src/FC341.lean src/ErdosProblems/Erdos341.lean src/ErdosProblems/Erdos341/Proof.lean src/ErdosProblems/Erdos341/Shield.lean 2>/dev/null || echo "  no sorry anywhere"
  echo "[axiom-audit] via LEAN_PATH (expect propext, Classical.choice, Quot.sound; NO sorryAx)"
  LEAN=$(ls -d "$ELAN_HOME"/toolchains/*/bin/lean | head -1)
  LP="$REPO/.lake/build/lib/lean"
  for p in "$REPO"/.lake/packages/*/; do
    if [ -d "$p/.lake/build/lib/lean" ]; then LP=$LP:$p/.lake/packages/$(basename "$p")/.lake/build/lib/lean; fi
  done
  echo "[axiom-audit] LEAN_PATH=$LP"
  LEAN_PATH="$LP" taskset -c 0-3 nice -n 10 timeout 3600 "$LEAN" audit_341.lean 2>&1
  echo "[controls] expect 4 type-mismatch failures"
  for ctl in controls/Control1.lean controls/Control2.lean controls/Control3.lean controls/Control4.lean; do
    LEAN_PATH="$LP" taskset -c 0-3 nice -n 10 timeout 3600 "$LEAN" "$ctl" > /tmp/ctl341_out.txt 2>&1
    rc=$?
    if [ $rc -ne 0 ] && grep -qi "type mismatch" /tmp/ctl341_out.txt; then
      echo "  $ctl: FAILS as expected (type mismatch)"
    else
      echo "  $ctl: UNEXPECTED rc=$rc"; head -5 /tmp/ctl341_out.txt
    fi
  done
  echo "===== END $(date -u +%Y-%m-%dT%H:%M:%SZ) ====="
} >> "$LOG" 2>&1
echo "bridge_check done -> $LOG"
