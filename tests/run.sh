#!/bin/sh
# cabmux's tests: run in a terminal of its own (100 by 30, by
# tests/drive.cby), keys typed into it, and what it draws read back.
#
#   tests/run.sh ./cabmux
set -eu
# (each box character one character, for grep: ─* is a line of them)
export LC_ALL=C.UTF-8
MUX=${1:-./cabmux}
case $MUX in /*) ;; *) MUX=$PWD/$MUX ;; esac
HERE=$(cd "$(dirname "$0")" && pwd)
fail() { echo "FAIL: $*"; echo "$out"; exit 1; }
drive() { cabby "$HERE/drive.cby" "$MUX" "$1" 2>/dev/null; }

out=$(drive "echo hello\r")
echo "$out" | grep -q "^|╭─*╮" || fail "one pane: its lines round it"
echo "$out" | grep -q "^|│hello " || fail "a command typed into the pane, and what it printed"
echo "$out" | grep -q "  1   shell .*Ctrl+B ? keys" || fail "the line along the bottom: the workspace, the pane's title, the keys said"
echo "ok   one pane: a shell in it, typed into, and the line along the bottom"

out=$(drive "^B\r;;echo second\r")
echo "$out" | grep -q "^|╭─*┬─*╮" || fail "Ctrl+B Enter: a second pane beside the first (a wide one split side by side)"
echo "$out" | grep -q "^|│ *│second " || fail "the new pane has the keys"
echo "ok   Ctrl+B Enter: a new pane beside, with the keys"

out=$(drive "^B\r;;^B\r;;echo third\r")
echo "$out" | grep -q "^|│ *├─*┤" || fail "a third: the tall one on the right split one above the other"
echo "$out" | grep -q "^|│ *│third " || fail "the third has the keys"
echo "ok   a third: the tall one split one above the other (smart tiling)"

out=$(drive "^B\r;;^Bh;echo left\r")
echo "$out" | grep -q "^|│left " || fail "Ctrl+B h: the pane on the left has the keys"
echo "ok   Ctrl+B h: the pane to the left"

out=$(drive "^B\r;;^B\r;;^Bw;;echo tabbed\r")
echo "$out" | grep -q "^|│.*│ shell  *shell  *│" || fail "Ctrl+B w: the two on the right as tabs, their bar"
echo "$out" | grep -q "^|│.*│tabbed " || fail "the shown tab has the keys"
echo "ok   Ctrl+B w: tabs, their bar above"

out=$(drive "^B\r;;^Bx;;echo alone\r")
echo "$out" | grep -q "^|╭─*╮" || fail "Ctrl+B x: back to one pane"
echo "ok   Ctrl+B x: the pane closed, the other has the room"

out=$(drive "^B2;;echo two\r")
echo "$out" | grep -q "  1  *2  " || fail "Ctrl+B 2: workspace 2, both said along the bottom"
echo "$out" | grep -q "^|│two " || fail "workspace 2's own pane"
echo "ok   Ctrl+B 2: another workspace, a pane of its own"

out=$(drive "^B?")
echo "$out" | grep -q "After Ctrl+B:" || fail "Ctrl+B ?: the keys"
echo "ok   Ctrl+B ?: the keys shown"
echo "all passed"
