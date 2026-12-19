# cabmux

Tiling in a terminal, written in [Cabby](https://github.com/cabby-lang/cabby):
shells in panes, tiled the way [Cabpatch](https://github.com/cabby-lang/cabpatch)
tiles windows, for an SSH session (or any terminal). By Thomas Paul Whalan.

```
cabmux                 the session "main": attached to, or started
cabmux new [NAME]      a new session (named, or numbered: 1, 2...)
cabmux attach [NAME]   attached to one (a for short; the only one there is, or main)
cabmux ls              the sessions there are
cabmux kill NAME       a session ended, its shells with it
```

**Sessions outlive their terminal.** A session's shells belong to a
server that cabmux starts in the background, on its own: close the
terminal, or lose the SSH connection, and they carry on, programs still
running. **Ctrl+B d** detaches on purpose. `cabmux` (or `cabmux attach`)
picks up where you were, at the new terminal's size. Attaching from a
second terminal takes the session over (the first is told it's attached
elsewhere). The session ends when its last shell does, or with Ctrl+B Q
or `cabmux kill`.

The sockets are in `$XDG_RUNTIME_DIR/cabmux` (or `$CABMUX_DIR`), a folder
that's yours alone: no one else on the computer can reach your shells.

**Smart tiling**, as Cabpatch's: a new pane splits the one you're in along
its longest side (side by side if it's wider than it looks tall, one above
the other if it's taller), so panes spiral inwards; or where you say
beforehand. **Tabs** and **stacked** panes, as Sway's. **Workspaces** 1 to
9. A line along the bottom: the workspaces, the pane's title, and the
time. In Cabpatch's colours (Catppuccin Mocha), drawn with truecolor.

## Keys

Everything is after **Ctrl+B** (as tmux has it), so the programs in the
panes have every other key, and Alt stays Cabpatch's.

| After Ctrl+B | |
|---|---|
| Enter (or c) | a new pane |
| b, v | the next pane beside this one, or below it (again: as it's chosen) |
| the arrows (or h j k l) | the pane that way (in tabs: the next tab) |
| x | the pane closed |
| w, s | tabs, or stacked: the pane and those beside it in one place (again: a split again) |
| m | the pane the master: half the screen, on the left |
| z | the pane the whole screen (again: back) |
| + and - | the pane bigger, smaller |
| 1 … 9 | a workspace (with Shift: the pane moved there) |
| [ | scrolling back: the arrows, PgUp and PgDn, g and G (the top, the bottom); q stops |
| ] | what was copied, pasted |
| d | detached: the session carries on |
| ? | the keys |
| Q | cabmux ended, every pane with it |
| Ctrl+B | Ctrl+B itself, to the program |

A pane closes by itself when its shell ends (`exit`); the last one ends cabmux.

## The mouse

- **A click** gives a pane the keys, or shows a tab.
- **A line between panes**, dragged, moves (the pane's right or bottom edge: the split it belongs to).
- **The wheel** scrolls a pane back (a full-screen program's screen, as less's or man's: its arrows). A pane scrolled back says how far in its top corner; typing in it goes back to the bottom.
- **Text dragged across** is chosen (lit), and copied as you let go: to the terminal's clipboard (OSC 52, which foot, Alacritty, kitty, WezTerm and Cabemu take, over SSH too), and kept for Ctrl+B ].
- A program that asks for the mouse (vim, htop, mc) has it in its pane instead, as it asked.

With the mouse cabmux's, the terminal's own choosing of text is Shift and the mouse, as with tmux.

## How it works

The cabmux in your terminal only passes on the keys and the terminal's
size, and writes what the session's server sends; the server (`cabmux
--server NAME`, started with `setsid`, so no terminal's going ends it)
has the shells and draws. They talk through the session's socket.

Each pane is a terminal of its own: a shell in a pseudo-terminal
(Cabby's `processes`, `in_terminal`), read without waiting
(`read_output_now`, Cabby 1.99.1) into a screen of cells (Cabemu's
`screen.cby`, which reads xterm's escape codes). The layout is Cabpatch's
`tiling.cby` (smart tiling, tabs), in cells. Each moment cabmux puts the
frame together cell by cell (the panes, the lines between them joined at
their corners, tabs' bars, the line along the bottom) and writes to the
terminal only the cells that changed. The terminal's made raw, and its
size asked, by the C library's own calls (`term.cby`).

## Building

Cabby 1.99.1 or newer:

```
make && sudo make install
make test      # cabmux run in a terminal of its own, keys typed in, what it draws read back
```

## Still to come

Copying with the keys, as well as the mouse; searching back through a
pane.
