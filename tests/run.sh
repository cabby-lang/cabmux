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
# (the sessions' sockets in a folder of the tests' own; any left at the end, ended)
export CABMUX_DIR=$(mktemp -d)
trap 'for S in $("$MUX" ls); do "$MUX" kill "$S" >/dev/null 2>&1 || true; done; rm -rf "$CABMUX_DIR"' EXIT
fail() { echo "FAIL: $*"; echo "$out"; exit 1; }
drive() { cabby "$HERE/drive.cby" "$MUX${2:+ $2}" "$1" 2>/dev/null; }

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

# scrolling back: Ctrl+B [ and PgUp; the wheel
out=$(drive "seq 100\r;^B[;\e[5~")
echo "$out" | grep -q "↑ [0-9]* of [0-9]*" || fail "Ctrl+B [ and PgUp: scrolled back, and how far said"
echo "$out" | grep -q "^|│50 " || fail "Ctrl+B [ and PgUp: the rows a page up"
out=$(drive "seq 100\r;\m64,10,10M")
echo "$out" | grep -q "↑ 3 of " || fail "the wheel: three rows back"
echo "ok   scrolling back: Ctrl+B [ with PgUp, and the wheel"

# the mouse: text dragged across, copied, and pasted (Ctrl+B ]); a line
# between panes dragged; a pane clicked has the keys
out=$(drive "echo abc\r;\m0,2,3M\m32,4,3M\m0,4,3m;echo ;^B];\r")
[ "$(echo "$out" | grep -c "^|│\$ echo abc ")" = 2 ] || fail "dragged across abc, copied, and pasted after echo"
out=$(drive "^B\r;;\m0,50,10M\m32,60,10M\m0,60,10m;\m0,10,10M\m0,10,10m;echo left\r")
echo "$out" | grep -q "^|╭─\{58\}┬" || fail "the line between two panes dragged ten along"
echo "$out" | grep -q "^|│left " || fail "the left pane clicked: it has the keys"
echo "ok   the mouse: text copied and pasted, a line dragged, a pane clicked"

# detached, and attached again: the shell as it was
out=$(drive "echo kept\r;^Bd")
echo "$out" | grep -q "^|\[detached from main\]" || fail "Ctrl+B d: detached, and said so"
[ "$("$MUX" ls)" = main ] || fail "detached, the session carries on: $("$MUX" ls)"
out=$(drive "" attach)
echo "$out" | grep -q "^|│kept " || fail "attached again: the shell as it was"
[ -z "$("$MUX" ls | grep -v '^no sessions$')" ] || fail "Ctrl+B Q: the session ended: $("$MUX" ls)"
echo "ok   Ctrl+B d: detached, the session carried on, and attached again as it was"

# the terminal gone (as an SSH connection dropping): the session carries on
timeout -s KILL 4 cabby "$HERE/drive.cby" "$MUX" "echo dropped\r;;;;;;;;" >/dev/null 2>&1 || true
sleep 0.5
[ "$("$MUX" ls)" = main ] || fail "its terminal gone, the session carries on: $("$MUX" ls)"
out=$(drive "" attach)
echo "$out" | grep -q "^|│dropped " || fail "attached again after its terminal went: the shell as it was"
echo "ok   its terminal gone (a connection dropped): the session carried on"

# named sessions: two at once, listed, one ended by name
out=$(drive "echo first\r;^Bd" "new work")
out=$(drive "^Bd" "new")
[ "$("$MUX" ls | tr '\n' ' ')" = "1 work " ] || fail "cabmux new work, and new (numbered): $("$MUX" ls | tr '\n' ' ')"
"$MUX" kill 1
sleep 0.3
[ "$("$MUX" ls)" = work ] || fail "cabmux kill 1: $("$MUX" ls)"
out=$(drive "" "attach work")
echo "$out" | grep -q "^|│first " || fail "cabmux attach work"
echo "$out" | grep -q "work  *1 " || fail "the session's name along the bottom"
echo "ok   named sessions: new, ls, kill, attach, and the name along the bottom"
echo "all passed"
