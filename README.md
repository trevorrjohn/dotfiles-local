# macOS Dotfiles

This repo contains macOS-specific dotfiles and setup scripts.

Copy your private/public SSH keypair to `~/.ssh`

```
mv ssh-key.pub ssh-key ~/.ssh

# start the ssh-agent
eval "$(ssh-agent -s)"

# tell ssh to use ssh key
cat > ~/.ssh/config <<-EOF
Host *
  AddKeysToAgent yes
  UseKeychain yes
  IdentityFile ~/.ssh/id_ed25519_202501
EOF

# test your connection
ssh -T git@github.com
```

Git commit signing in this repo uses SSH signatures, with the signing key expected at `~/.ssh/id_ed25519_202501.pub`.

# Installation

1. Clone down dotfiles dirs (Thoughtbot's and this one)

```bash
git clone https://github.com/thoughtbot/dotfiles.git ~/dotfiles
git clone git@github.com:trevorrjohn/dotfiles-local.git ~/dotfiles-local
```

2. Follow the instructions [here](https://github.com/thoughtbot/dotfiles#install)

3. Optionally, download `trevor-gpg-private.asc` and `trevor-gpg-public.asc` from 1Password to `~/Downloads` before running the script

4. Run the setup script

```bash
cd ~/dotfiles-local
cp zshrc.local.example zshrc.local
cp zshenv.local.example zshenv.local
./setup.sh
```

Config links are applied before package installation, so a Homebrew failure does not
prevent them from being updated. To refresh only the local config links:

```bash
./setup.sh --links-only
```

Existing files or directories at config destinations are moved into uniquely named
backup directories beside the links. Hyprspace and Herdr are reloaded when available;
reload failures are reported without undoing the links.

`zshrc.local` is intentionally gitignored in this repo. Use `zshrc.local.example` as the starting point for machine-specific shell config.

`zshenv.local` is also intentionally gitignored in this repo. Use `zshenv.local.example` as the starting point for shell environment secrets; `setup.sh` symlinks it to `~/.zshenv.local`.

After setup:

1. Add `~/.ssh/id_ed25519_202501.pub` as an authentication key in GitHub if you have not already.
2. Add the same key again in GitHub under Settings -> SSH and GPG keys as a signing key.
3. Verify signing is active with `git config --get user.signingkey` and `git config --get gpg.format`.
4. Verify a signed commit with `git commit --allow-empty -m "test signing"` followed by `git log --show-signature -1`.

This will install and configure:
- [Alacritty](https://alacritty.org) and [Ghostty](https://ghostty.org) terminal configs
- Hyprspace window manager (`hyprspace-config` → `~/.config/hyprspace/config.toml`), with persistent workspaces 1–9 and 0; use Alt+number to switch and Alt+Shift+number to move a window
- [Herdr](https://herdr.dev) with tmux-style keybindings and terminal/UI preferences
- [mise](https://mise.jdx.dev) for runtime/tool version management
- [zoxide](https://github.com/ajeetdsouza/zoxide) for smarter cd
- GPG with agent config (optional, imports key from 1Password if downloaded)
- [tmux](https://github.com/tmux/tmux)
- [Hammerspoon](https://www.hammerspoon.org) for workspace switching and the Device Hub shortcut
- [Neovim](https://neovim.io) with [config](https://github.com/trevorrjohn/nvim-config)
- [Atkinson Hyperlegible Next](https://fonts.google.com/specimen/Atkinson+Hyperlegible+Next) font
- Git user config (prompted during setup) with SSH commit signing and `~/.ssh/allowed_signers` verification setup

# Android on macOS

`zshrc.local.example` is set up to use `~/Library/Android/sdk` as `ANDROID_SDK_ROOT` on macOS. When the SDK directories exist, it also adds these to `PATH` automatically:

- `platform-tools`
- `emulator`
- `cmdline-tools/latest/bin`

## Install the SDK tools

If you do not already have `sdkmanager`, install the Android command line tools with Homebrew:

```bash
brew install android-commandlinetools
```

Create the SDK root and install the packages needed for `adb`, builds, and the emulator:

```bash
mkdir -p "$HOME/Library/Android/sdk"

sdkmanager --sdk_root="$HOME/Library/Android/sdk" \
  "platform-tools" \
  "platforms;android-35" \
  "build-tools;35.0.0" \
  "emulator" \
  "system-images;android-35;google_apis;arm64-v8a" \
  "cmdline-tools;latest"
```

Open a new shell after install, or reload your shell config:

```bash
source ~/.zshrc
```

Verify the tools are available:

```bash
which adb
which emulator
which avdmanager
adb version
```

## Create and run an emulator

Use the `avdmanager` installed inside the SDK root:

```bash
"$HOME/Library/Android/sdk/cmdline-tools/latest/bin/avdmanager" create avd \
  -n pixel-9 \
  -k "system-images;android-35;google_apis;arm64-v8a" \
  -d pixel_9
```

List available devices:

```bash
avdmanager list device | rg pixel
```

Start the emulator:

```bash
emulator -avd pixel-9
```

List available emulators:

```bash
emulator -list-avds
```

## Workspace switcher

Hammerspoon maps Command-Tab to a Hyprspace workspace switcher showing the apps on workspaces 1–9 and 0. The first Command-Tab highlights the active workspace. Keep Command held and tap Tab again to advance (Shift-Tab reverses), then release Command to switch. Escape cancels. Empty workspaces other than the active workspace are hidden from the switcher; Alt+number still opens them.

Option-Tab opens Apple’s app switcher; keep Option held and use Tab as usual. Shift-Tab cycles backward, releasing Option selects, and Escape cancels. Command-Option-Tab also opens Apple’s app switcher.

To disable both mappings until the next Hammerspoon reload, run `hs -c "workspaceSwitcher.stop()"`. Reload with `hs -c "hs.reload()"`. Hammerspoon needs Accessibility permission; Secure Input can prevent these shortcuts from being observed.

Option-Shift-D brings Device Hub and its simulator windows to the current Hyprspace workspace; press it again while Device Hub is frontmost to hide it.

Hammerspoon also checks macOS app registration once a minute. If a regular app
reports an invalid process ID on two consecutive checks, it sends one notification
per affected app until registration recovers. This catches the state where an app
is running but disappears from Hyprspace after an update. For Discord, it also
refreshes the affected bundle's registration and gracefully relaunches it. This
can interrupt a call. Recovery is attempted once per bundle path per Hammerspoon
session; other apps only produce a notification.
Run `hs -c "appRegistrationMonitor.check()"` to trigger an extra check.
Run `hs -c "print(hs.inspect({check = appRegistrationMonitor.lastCheck, repair = appRegistrationMonitor.lastRepair}))"`
to inspect the most recent query and repair result.
