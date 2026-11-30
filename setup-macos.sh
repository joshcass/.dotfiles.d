#!/bin/bash
# macOS (work laptop) setup: AeroSpace + Karabiner + StableBar, the sway-like setup.
# setup.sh is the Arch bootstrap on main; this lives only on work-laptop.
# Assumes Homebrew is installed. Safe to re-run.

fancy_echo() {
  local cyan=$(tput setaf 6)
  local yellow=$(tput setaf 3)
  local normal=$(tput sgr0)
  local fmt="$1"
  shift

  printf "\n${cyan}~~> ${yellow}$fmt${normal}\n" "$@"
}

export SETUP_DIR=$HOME/.dotfiles.d

if ! command -v brew >/dev/null; then
  echo "Homebrew not found. Install it first: https://brew.sh"
  exit 1
fi

if [ ! -d "$SETUP_DIR" ]; then
  fancy_echo "Cloning dotfiles repo"
  git clone -b work-laptop https://github.com/joshcass/.dotfiles.d.git "$SETUP_DIR"
fi

fancy_echo "Trusting third-party tap (AeroSpace)"
brew tap nikitabobko/tap
brew trust --cask nikitabobko/tap/aerospace

fancy_echo "Installing window manager, keyboard remapping, bar and font"
brew install --cask aerospace karabiner-elements stablebar font-hack-nerd-font

fancy_echo "Creating symlinks for config files"
mkdir -p "$HOME/.config"
for item in "$SETUP_DIR"/conf.d/config/*; do
  ln -sfn "$item" "$HOME/.config/$(basename "$item")"
done

fancy_echo "Hiding the Dock (auto-hide with a very long delay)"
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 1000
killall Dock

fancy_echo "Done. Manual steps left:"
cat <<'EOF'
  1. Open AeroSpace and Karabiner-Elements; grant Accessibility / Input Monitoring
     permissions when asked. AeroSpace starts at login after that (start-at-login).
  2. Open StableBar and go through its setup: allow Automation (hides the macOS
     menu bar) and Accessibility, pick NO preset (keeps the dotfiles widgets), and
     leave "Open at login" on. Setup may save the bar back to the top edge; if so,
     `git checkout conf.d/config/stablebar/config.json` and StableBar reloads it.
     Bar config + scripts: conf.d/config/stablebar (symlinked to ~/.config/stablebar).
  3. Install Amphetamine from the App Store. The first time you click the
     Amphetamine item in StableBar, allow StableBar to control Amphetamine.
  4. Keep macOS on a single desktop (Mission Control) and don't bind
     Cmd+F-keys in System Settings > Keyboard Shortcuts; AeroSpace uses them.
EOF
