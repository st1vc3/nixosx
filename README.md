# nixosx

Declarative Apple Silicon macOS configuration built with nix-darwin, Home Manager, and Homebrew.

This repository manages system defaults, applications, command-line tools, shell configuration, development tools, browser settings, and a keyboard-driven desktop environment. It is a personal setup published as a reference and starting point for forks.

## Requirements

- An Apple Silicon Mac
- Administrator access
- Internet access
- Xcode Command Line Tools
- A GitHub SSH key accepted by GitHub

The SSH key is required because the wallpaper flake input is a private repository (`st1vc3-devops-dude/nix-data`). Forks must replace or remove that input before installation.

## Before installing

Review these machine-specific values:

- Change the default `user` in `flake.nix` if your macOS account is not `stivce`. `bootstrap.sh` also records your account in `.env` (see [Local configuration](#local-configuration)).
- Keep the host label consistent across `flake.nix`, `bootstrap.sh`, `rebuild.sh`, and `.github/workflows/ci.yml` if you rename `mac`.
- Replace the private `wallpaper` input in `flake.nix`. To remove it instead, also drop it from the `outputs` arguments and `specialArgs` in `flake.nix`, the wallpaper activation in `configuration.nix`, and the `--override-input wallpaper` flags in `.github/workflows/ci.yml`.
- Replace the Git identity in `modules/home/shell.nix`.
- Review `home/AGENTS.md`, which is installed for Claude, Codex, and opencode, and `home/.claude/`, which holds Claude Code settings and agents.
- Review the `cc`, `co`, and `cx` aliases in `modules/home/shell.nix`, since they run agents with reduced safety restrictions.

Homebrew activation uses `cleanup = "zap"`. Every formula and cask that should remain installed must be declared in `configuration.nix`. Undeclared Homebrew packages and applications are removed during activation.

## Fresh installation

Clone the repository:

```sh
git clone https://github.com/st1vc3/nixosx.git
cd nixosx
```

If macOS prompts to install the Command Line Tools, complete that installation before continuing. Then run:

```sh
./bootstrap.sh
```

The bootstrap process installs a pinned, checksum-verified Determinate Nix when needed, links the repository at `~/.dotfiles`, records the account name in `.env`, fetches the flake inputs, applies the system configuration, initializes Zen extensions, starts AeroSpace, and verifies skhd.

### Local configuration

Machine-specific names and hosts live in `.env`, which is not tracked, so they
never reach the repository. Copy `.env.example` to `.env` and fill it in;
`bootstrap.sh` creates it and sets `DOTFILES_USER` for you.

| Variable | Used by |
| --- | --- |
| `DOTFILES_USER` | The account `flake.nix` builds for |
| `DOTFILES_WORK_MACHINE` | `true` installs work-only casks (Teams, Webex); `false` (default) skips them |
| `HERDR_REMOTE` | SSH target for the `rcc` remote Herdr session |

Because the account name comes from the environment, `bootstrap.sh` and
`rebuild.sh` evaluate the flake with `--impure`. Pure evaluation, as in CI,
falls back to the default account in `flake.nix`.

macOS may request Accessibility access for AeroSpace, skhd, and Hammerspoon. Grant it under System Settings > Privacy & Security > Accessibility. Hammerspoon also needs Screen Recording (same place) to blur what is behind the shortcut overlay.

## Updating the machine

After changing system or Home Manager configuration, apply it with:

```sh
./rebuild.sh
```

That builds from the versions already pinned in `flake.lock` and leaves them alone, so it is reproducible. It also never upgrades Homebrew packages, because `homebrew.onActivation.upgrade` is off in `configuration.nix`; activation installs what is declared and missing, and `cleanup = "zap"` removes what is undeclared, but installed versions stay put. After switching, it runs `check-skhd.sh` (see [Keyboard shortcuts](#keyboard-shortcuts)); pass `--no-skhd-check` to skip that.

Moving those versions forward is a separate, explicit step:

```sh
./upgrade.sh
```

`upgrade.sh` runs `nix flake update`, activates the result through `rebuild.sh`, checks skhd, runs `brew update` and `brew upgrade`, and finally installs pending macOS updates with `softwareupdate`. The system build deliberately happens before Homebrew, so a bad input bump fails while the machine is still entirely on its old versions and only `flake.lock` has changed, which one `git checkout` undoes. A failed skhd check does not stop the upgrade, since the system has already switched by then; it is reported at the end, and the script exits non-zero. macOS goes last because its updates may need a restart.

The resulting `flake.lock` diff is left uncommitted on purpose. Review and commit it, or the next `rebuild.sh` will not reproduce what is actually installed.

| Option | Effect |
| --- | --- |
| `--gc [DAYS]` | After the switch, delete generations and store paths older than `DAYS` (default 30) |
| `--no-macos` | Skip the macOS update step |
| `--restart` | Let `softwareupdate` restart the Mac when an update requires it |

Both scripts are also shell functions, `rebuild` and `upgrade`, defined in `modules/home/shell.nix`. They run from any directory and `rehash` afterwards, even when a later step failed, so newly installed binaries are on `PATH` immediately. `generations` lists the system generations and `rollback_system` switches back to the previous one.

Most configuration under `home/` is linked into the home directory as live symlinks into the repository, so edits take effect without a rebuild. Two files are templates that obojeno renders with the current wallpaper's colors instead: `home/.simplebarrc` becomes `~/.simplebarrc`, and `home/.hammerspoon/overlay-theme.css` becomes the shortcut overlay's theme. Edit the templates, not the generated files.

## Validation

Run the same core checks used by CI without changing the active system:

```sh
nix flake check --no-build
nix build .#darwinConfigurations.mac.system --dry-run
shellcheck bootstrap.sh rebuild.sh upgrade.sh check-skhd.sh
```

Use the configured host label instead of `mac` if it was renamed. CI cannot reach the private wallpaper input, so it substitutes `.github/wallpaper-stub` with `--override-input`. Beyond the checks above, it builds the full system, lints the workflow with actionlint, the JSON files with jq and the TOML files with taplo, starts Neovim headless with the plugins pinned in `lazy-lock.json`, and verifies the repository's ignore rules. See `.github/workflows/ci.yml`.

## Managed environment

The configuration includes:

- macOS defaults for Finder, Dock, keyboard, trackpad, appearance, and screenshots
- Homebrew applications, command-line tools, and fonts
- Zsh, Git, Starship, fzf, zoxide, and shell aliases
- SSH client defaults
- Neovim with its plugin and theme configuration
- Kitty as the terminal
- AeroSpace for tiling window management
- skhd for keyboard shortcuts
- borders for active-window highlighting
- Übersicht with Simple Bar for workspaces and system status
- Hammerspoon for the keyboard shortcut overlay
- obojeno for wallpaper-driven colors across Kitty, borders, Starship, Simple Bar, and the shortcut overlay
- Zen preferences and managed browser extensions
- Shared configuration for Claude, Codex, opencode, and Herdr

Nix dependencies and source inputs are pinned by `flake.lock`. Homebrew packages are not pinned: a missing package installs at the version in the local Homebrew index, and installed packages only move forward through `upgrade.sh`.

## Keyboard shortcuts

The left Option key is the window-management modifier. The right Option key remains available for German ISO keyboard characters.

Hold Option+Escape for 250 ms to show the complete shortcut reference. Release either key to dismiss it.

| Shortcut | Action |
| --- | --- |
| left Option+Return | Focus Kitty, or open it on workspace 1 |
| left Option+Shift+Return | Open Kitty running Herdr on workspace 1 |
| left Option+S | Open or focus Zen on workspace B |
| left Option+H/J/K/L | Focus a window by direction |
| left Option+Shift+H/J/K/L | Move a window by direction |
| left Option+1..4/B/C | Switch workspace |
| left Option+Shift+1..4/B/C | Move the current window to a workspace |
| left Option+Tab | Return to the previous workspace |
| left Option+Shift+Tab | Move the current workspace to the next display |
| left Option+F | Toggle fullscreen |
| left Option+R | Flatten the current layout |
| left Option+- / , | Switch to tiles / accordion layout |
| left Option+ß / ´ | Shrink / grow the window by 50 px |
| Control+left Option+H/J/K/L | Join with a neighboring window |
| Control+left Option+Backspace | Close every window except the current one |
| Command+E | Open Finder on workspace F |
| Command+Shift+3 | Save a region screenshot to `~/Pictures/screenshots` |
| Command+Shift+4 | Copy a region screenshot |
| Command+Shift+5 | Open macOS capture controls |

The layout and resize keys are bound by key position and labeled for a German ISO layout. The authoritative shortcut definitions are in `home/.config/skhd/skhdrc`. Window rules are in `home/.config/aerospace/aerospace.toml`.

If skhd stops receiving shortcuts, restart it with:

```sh
launchctl kickstart -k gui/$UID/org.nixos.skhd
```

Run `./check-skhd.sh` to verify the service and its Accessibility permission. A changed Nix store path can require granting skhd access again after a rebuild.

## Repository layout

| Path | Purpose |
| --- | --- |
| `flake.nix` | Inputs, machine definition, and CI development shell |
| `flake.lock` | Pinned Nix inputs |
| `configuration.nix` | System defaults, Homebrew, services, and wallpaper activation |
| `home.nix` | Home Manager entry point |
| `modules/home/shell.nix` | Shell, Git, and prompt configuration |
| `modules/home/ssh.nix` | SSH client configuration |
| `modules/home/development.nix` | Editor, agent, and Herdr integration |
| `modules/home/desktop.nix` | Terminal, window manager, shortcuts, status bar, theming, and launch agents |
| `modules/home/zen.nix` | Zen preferences and extension management |
| `home/` | Configuration linked into the user home directory |
| `patches/` | Checked patches for pinned upstream sources |
| `bootstrap.sh` | First installation |
| `rebuild.sh` | Subsequent system activation from the current pins |
| `upgrade.sh` | Moves Nix pins, Homebrew packages, and macOS forward, then activates |
| `check-skhd.sh` | skhd health and permission check |
| `.env.example` | Template for the untracked, machine-specific `.env` |
| `AGENTS.md`, `CLAUDE.md` | Instructions for coding agents (`CLAUDE.md` imports `AGENTS.md`) |
| `.github/` | CI workflow, Dependabot, and the wallpaper stub CI builds with |

## Operational notes

- Simple Bar is pinned through `flake.lock`, patched from `patches/` to show the network address, and installed into Übersicht's widget directory.
- Simple Bar settings are declared in `home/.simplebarrc` and should be changed there.
- The network widget needs Location Services access for Übersicht to display the Wi-Fi name on macOS versions that restrict network metadata.
- The Obojeno cask's menu bar app runs the obojeno daemon. Until obojeno has picked a wallpaper, activation sets the initial one from the `wallpaper` input with `desktoppr`; after that, rebuilds keep whatever obojeno chose.
- Neovim downloads its plugins on first launch through lazy.nvim, at the commits pinned in `lazy-lock.json`.
- GitHub HTTPS URLs are rewritten to SSH by the Git configuration in `modules/home/shell.nix`.
- The generated Home Manager configuration manpage is disabled because its upstream derivation currently emits an invalid store-context warning.

## Support and reuse

This is a personal configuration repository. Fork it and adapt it rather than submitting feature requests or pull requests. Genuine defects can be reported through GitHub Issues.

## License

Licensed under MIT No Attribution. See `LICENSE`.
