# macOS config

## First-time setup

Clone this repo into `~/.config`, then run the installer:

```sh
git clone https://github.com/MantasImb/config.git ~/.config
bash ~/.config/bootstrap.sh --dry-run
bash ~/.config/bootstrap.sh
```

If Git is unavailable, run `xcode-select --install`, finish the Command Line
Tools installation, then retry. If `~/.config` already contains files, clone
into another directory (for example `~/dotfiles`) and run `bash ~/dotfiles/bootstrap.sh`.
Do not replace an existing `~/.config` directory.

The script installs Homebrew if needed (its installer may ask for your password
or Command Line Tools), then installs the tools, apps, and 0xProto Nerd Font
listed in [Brewfile](Brewfile). Ghostty is the terminal used by this setup.
If 0xProto Nerd Font files already exist in `~/Library/Fonts` or `/Library/Fonts`,
the font cask is skipped to preserve your manually installed version. Only Bun
and AeroSpace are explicitly trusted from their third-party taps; the setup
does not trust entire taps or change trust for unrelated packages.

It connects the app configs under `~/.config`, links the tmux config to
`~/.tmux.conf`, exposes `ready-tmux` and `tmux-sessionizer` in `~/.local/bin`,
and creates `~/repos` for the session picker. It adds one source line to
`~/.zshrc` for the shared [shell configuration](shell/zshrc), then installs
TPM and tmux plugins automatically using a temporary tmux server.

Open a new terminal when setup finishes. Open `nvim` to let LazyVim install its
plugins; language servers and formatters may finish installing on first use.
Existing tmux sessions pick up config changes when you press `Control-Space`,
then `r`, or run `tmux source-file ~/.config/tmux/tmux.conf`.

## Safe reruns

Run `bash ~/.config/bootstrap.sh` again to install missing dependencies and
reconnect configs. Already installed Homebrew packages are not upgraded, and
the shell source line is only added once. The script does not uninstall apps
or update already installed tmux plugins.

Conflicting config files or directories are moved to sibling paths named
`<name>.backup.<timestamp>.<pid>` before creating links. An existing `.zshrc`
is copied to a backup before appending the source line; its existing content
is preserved. Review old shell customizations if they duplicate these settings.
Restore a config backup by removing the new symlink and moving the backup back
to its original name. Backups are never removed automatically.

`--dry-run` prints planned changes without downloading, installing, or writing
anything. You can run it before every setup. A failed run stops at the failing
step; resolve the reported issue and rerun.

## Manual steps

- In System Settings → Keyboard → Keyboard Shortcuts → Input Sources, disable
  the Control-Space shortcut so tmux can use it as its prefix.
- Launch AeroSpace and grant Accessibility access when prompted. Grant other
  app permissions as needed and sign in to apps such as 1Password.
- If Ghostty has a config in `~/Library/Application Support/com.mitchellh.ghostty/`,
  review it: macOS loads it after the repo config, so it may override these settings.
- If you use a custom `XDG_CONFIG_HOME`, point it at `~/.config` for this setup.

## Maintaining the setup

Edit `Brewfile` to change installed software and `shell/zshrc` to change aliases,
the prompt, shell completion, fzf bindings, or syntax highlighting. Homebrew's
location is detected for Apple Silicon and Intel Macs.

The old `rio/` config remains in the repo for reference; bootstrap does not
install or configure Rio.
