# restses

`restses` is a small wrapper around kitty session dumps.

It saves the state of a running kitty instance to `~/.local/share/kitty-sessions/<name>.kitty`, restores a saved session into a new kitty window, deletes saved sessions, and provides an interactive launcher:

- inside a terminal: `fzf`
- outside a terminal on Wayland: `rofi`

## What it restores

This uses `kitty @ ls --output-format session` for saving and `kitty --detach --session ...` for restore.

That means it can usually restore:

- kitty OS windows, tabs, and splits
- working directories
- shell launch commands that kitty can reconstruct

It does not checkpoint arbitrary live processes with in-memory state.

## Dependencies

Required:

- `kitty`

Interactive:

- `fzf` for terminal menus
- `rofi` for Wayland menus started outside a terminal

## Install

From this directory:

```bash
./install.sh
```

The installer will:

1. install `bin/restses` to `~/.local/bin/restses`
2. ensure these lines exist in `~/.config/kitty/kitty.conf`

```conf
allow_remote_control socket-only
listen_on unix:@kitty-{kitty_pid}.sock
```

Restart kitty after the first install.

## Usage

```bash
restses
restses saveas dev
restses dev
restses delete dev
```

## Files

- `bin/restses`: main script
- `docs/kitty.conf.snippet`: required kitty config lines
- `install.sh`: installer

## Notes

If more than one kitty instance is running and `KITTY_LISTEN_ON` is not set, `restses` will try to discover sockets. If it finds more than one, it will ask you to choose one with `fzf`.
