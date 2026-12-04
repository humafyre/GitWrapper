#!/usr/bin/env bash
# =============================================================================
#  GitWrapper installer - Git Bash (Windows), Linux, macOS
#
#      curl -fsSL https://raw.githubusercontent.com/humafyre/GitWrapper/main/install.sh | bash
#
#  What it does:
#    1. downloads GitWrapper to ~/.gitwrapper (git clone, or a .tar.gz when
#       git is missing). If it is already there, it is updated instead.
#    2. adds the git shorthands to ~/.bashrc, and to ~/.zshrc if zsh is
#       installed
#    3. in Git Bash on Windows, also sets up Command Prompt (cmd.exe)
#
#  Run it again at any time to update. To remove GitWrapper:
#      curl -fsSL https://raw.githubusercontent.com/humafyre/GitWrapper/main/uninstall.sh | bash
#
#  Options (environment variables), for example:
#      curl -fsSL .../install.sh | GITWRAPPER_SKIP_CMD=1 bash
#
#      GITWRAPPER_DIR        install folder          (default: ~/.gitwrapper)
#      GITWRAPPER_REPO       git repository URL      (default: GitHub)
#      GITWRAPPER_REF        branch or tag           (default: main)
#      GITWRAPPER_SKIP_BASH  1 = do not touch ~/.bashrc
#      GITWRAPPER_SKIP_ZSH   1 = do not touch ~/.zshrc
#      GITWRAPPER_SKIP_CMD   1 = do not set up cmd.exe (Git Bash on Windows)
# =============================================================================

# Nothing runs until main() is called on the very last line, so a download
# that gets cut off half-way can never execute half a script.

setup_colors() {
  if [ -t 1 ]; then
    C_BLUE=$'\033[1;34m' C_GREEN=$'\033[32m' C_YELLOW=$'\033[33m' C_RED=$'\033[31m' C_RESET=$'\033[0m'
  else
    C_BLUE='' C_GREEN='' C_YELLOW='' C_RED='' C_RESET=''
  fi
}
step() { printf '%s==>%s %s\n' "$C_BLUE" "$C_RESET" "$*"; }
ok()   { printf '    %s%s%s\n' "$C_GREEN" "$*" "$C_RESET"; }
warn() { printf '    %swarning:%s %s\n' "$C_YELLOW" "$C_RESET" "$*" >&2; }
die()  { printf '%serror:%s %s\n' "$C_RED" "$C_RESET" "$*" >&2; exit 1; }

have()         { command -v "$1" >/dev/null 2>&1; }
is_windows()   { case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) return 0 ;; *) return 1 ;; esac; }
is_gitwrapper() { [ -f "$1/cmd/gitwrapper-init.cmd" ] && [ -f "$1/bash/git-aliases.sh" ]; }
is_empty_dir() { [ -d "$1" ] && [ -z "$(ls -A "$1")" ]; }

# Download a fresh copy of GitWrapper into $1 (which must not exist yet).
fetch_to() {
  local target="$1"
  if have git; then
    git clone --quiet --branch "$GW_REF" "$GW_REPO" "$target" ||
      die "git clone failed ($GW_REPO, $GW_REF)."
    return
  fi
  local url="${GW_REPO%.git}/archive/$GW_REF.tar.gz"
  mkdir -p "$target"
  if have curl; then
    curl -fsSL "$url" | tar -xzf - -C "$target" --strip-components=1 ||
      die "Download failed: $url"
  elif have wget; then
    wget -qO- "$url" | tar -xzf - -C "$target" --strip-components=1 ||
      die "Download failed: $url"
  else
    die "Need git, curl or wget to download GitWrapper."
  fi
}

# Put the files in $GW_DIR: update an existing clone, or download a new copy.
install_files() {
  if [ -e "$GW_DIR" ] && ! is_gitwrapper "$GW_DIR" && ! is_empty_dir "$GW_DIR"; then
    die "$GW_DIR already exists and is not a GitWrapper folder. Move it away or set GITWRAPPER_DIR to another folder."
  fi

  if is_gitwrapper "$GW_DIR" && [ -d "$GW_DIR/.git" ] && have git; then
    step "Updating $GW_DIR"
    if git -C "$GW_DIR" pull --ff-only --quiet; then
      ok "Up to date: $(git -C "$GW_DIR" log -1 --format='%h %s')"
    else
      warn "Could not update (local changes in $GW_DIR?). Keeping the current version."
    fi
    return
  fi

  step "Downloading GitWrapper to $GW_DIR"
  GW_TMP="$GW_DIR.tmp.$$"
  rm -rf "$GW_TMP"
  fetch_to "$GW_TMP"
  is_gitwrapper "$GW_TMP" || die "The download looks incomplete (from $GW_REPO, $GW_REF)."
  # Only reached when $GW_DIR is missing, empty, or an older GitWrapper copy.
  rm -rf "$GW_DIR"
  mv "$GW_TMP" "$GW_DIR"
  GW_TMP=''
  ok "Downloaded"
}

main() {
  set -euo pipefail
  setup_colors

  GW_REPO="${GITWRAPPER_REPO:-https://github.com/humafyre/GitWrapper.git}"
  GW_REF="${GITWRAPPER_REF:-main}"
  GW_DIR="${GITWRAPPER_DIR:-$HOME/.gitwrapper}"
  while [ "${GW_DIR%/}" != "$GW_DIR" ] && [ "$GW_DIR" != "/" ]; do GW_DIR="${GW_DIR%/}"; done
  case "$GW_DIR" in
    /*|[A-Za-z]:*) ;;
    *) GW_DIR="$PWD/$GW_DIR" ;;
  esac
  GW_TMP=''
  trap '[ -n "$GW_TMP" ] && rm -rf "$GW_TMP"' EXIT

  echo
  step "Installing GitWrapper"
  have git || warn "git is not installed. GitWrapper will download, but the shorthands need git to do anything."

  install_files

  # bash, plus zsh when it is installed. register.sh picks the shells the same
  # way (and reads the same GITWRAPPER_SKIP_* variables).
  local shells=''
  if [ "${GITWRAPPER_SKIP_BASH:-}" = 1 ]; then
    step "Skipping bash (GITWRAPPER_SKIP_BASH=1)"
  else
    shells='bash'
  fi
  if have zsh; then
    if [ "${GITWRAPPER_SKIP_ZSH:-}" = 1 ]; then
      step "Skipping zsh (GITWRAPPER_SKIP_ZSH=1)"
    else
      shells="${shells:+$shells and }zsh"
    fi
  fi
  if [ -n "$shells" ]; then
    step "Setting up $shells"
    bash "$GW_DIR/bash/register.sh" | sed 's/^/    /'
  fi

  local cmd_failed=''
  if is_windows; then
    if [ "${GITWRAPPER_SKIP_CMD:-}" = 1 ]; then
      step "Skipping Command Prompt (GITWRAPPER_SKIP_CMD=1)"
    else
      step "Setting up Command Prompt (cmd.exe)"
      if ! powershell.exe -NoProfile -ExecutionPolicy Bypass \
             -File "$(cygpath -w "$GW_DIR/cmd/register.ps1")" | sed 's/^/    /'; then
        cmd_failed=1
        warn "Could not set up cmd.exe. Double-click $(cygpath -w "$GW_DIR/cmd/install.cmd") instead."
      fi
    fi
  fi

  echo
  if [ -n "$cmd_failed" ]; then
    printf '%sGitWrapper is installed, but cmd.exe still needs to be set up (see above).%s\n' "$C_YELLOW" "$C_RESET"
  else
    printf '%sGitWrapper is installed!%s\n' "$C_GREEN" "$C_RESET"
  fi
  echo "  Folder : $GW_DIR"
  echo "  Next   : open a new terminal and try: gs"
  echo "           type ghelp to list all shorthands"
  if is_windows; then echo "           open a new Command Prompt window for cmd.exe"; fi
  echo "  Update : run the same install command again"
  echo "  Remove : curl -fsSL https://raw.githubusercontent.com/humafyre/GitWrapper/main/uninstall.sh | bash"
  echo
}

main "$@"
