#!/bin/bash
# FoxMusic Linux updater: wait exit -> replace -> restart -> verify, rollback on failure.
# usage: updater.sh <target_exe> <new_exe> <result_file> <tag>
set -u
TARGET="$1"; NEW="$2"; RES="$3"; TAG="$4"
write_res() { printf '%s' "$1" > "$RES"; }
cleanup_old() { [ -f "$TARGET.old" ] && rm -f "$TARGET.old"; }
# wait for the running app to exit (max 20s)
i=0
while pgrep -f "$TARGET" >/dev/null 2>&1 && [ $i -lt 40 ]; do sleep 0.5; i=$((i+1)); done
if ! mv -f "$TARGET" "$TARGET.old" 2>/dev/null; then write_res "fail:cannot-rename-old"; exit 1; fi
if ! cp -f "$NEW" "$TARGET" 2>/dev/null; then mv -f "$TARGET.old" "$TARGET" 2>/dev/null; write_res "fail:copy-failed"; exit 1; fi
chmod +x "$TARGET"
nohup "$TARGET" >/dev/null 2>&1 &
sleep 3
if pgrep -f "$TARGET" >/dev/null 2>&1; then
  write_res "ok $TAG"
  cleanup_old
  rm -f "$NEW"
else
  mv -f "$TARGET.old" "$TARGET" 2>/dev/null
  write_res "fail:new-exit-early"
fi
