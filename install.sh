#!/bin/sh
# kisetsu installer. Usage:
#   curl -fsSL https://raw.githubusercontent.com/binaryofbaaj/kisetsu/main/install.sh | sh
# Options (environment): PREFIX=~/.local (install location), KISETSU_FROM_SOURCE=1 (build instead of download).
set -eu

REPO="${KISETSU_REPO:-binaryofbaaj/kisetsu}"
PREFIX="${PREFIX:-$HOME/.local}"

say() { printf '\033[38;5;218mkisetsu\033[0m %s\n' "$1"; }
fail() { printf '\033[1;31mkisetsu\033[0m %s\n' "$1" >&2; exit 1; }

[ "$(uname -s)" = "Darwin" ] || fail "This installer is for macOS. On Windows, see install.ps1 in the README."
major=$(sw_vers -productVersion | cut -d. -f1)
[ "$major" -ge 13 ] || fail "kisetsu needs macOS 13 Ventura or later (this Mac runs $(sw_vers -productVersion))."

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

if [ "${KISETSU_FROM_SOURCE:-0}" != "1" ] &&
   curl -fsSL "https://github.com/$REPO/releases/latest/download/kisetsu-macos.tar.gz" -o "$tmp/kisetsu.tar.gz" 2>/dev/null; then
    tar -xzf "$tmp/kisetsu.tar.gz" -C "$tmp"
    say "Downloaded the latest release."
else
    if ! xcrun --find swiftc >/dev/null 2>&1; then
        xcode-select --install 2>/dev/null || true
        fail "Building needs Apple's Command Line Tools. Finish their install, then run this again."
    fi
    say "Building from source..."
    curl -fsSL "https://github.com/$REPO/archive/refs/heads/main.tar.gz" | tar -xz -C "$tmp"
    src=$(find "$tmp" -maxdepth 1 -type d -name 'kisetsu*' | head -n 1)
    (cd "$src" && make -s .build/kisetsu) || fail "Build failed."
    mkdir -p "$tmp/kisetsu/bin" && cp "$src/.build/kisetsu" "$tmp/kisetsu/bin/"
fi

[ -x "$tmp/kisetsu/bin/kisetsu" ] || fail "The download didn't contain kisetsu."
mkdir -p "$PREFIX/bin"
cp "$tmp/kisetsu/bin/kisetsu" "$PREFIX/bin/kisetsu"
xattr -d com.apple.quarantine "$PREFIX/bin/kisetsu" 2>/dev/null || true
"$PREFIX/bin/kisetsu" --help >/dev/null || fail "Installed, but kisetsu didn't start. Try KISETSU_FROM_SOURCE=1."

case ":$PATH:" in
    *":$PREFIX/bin:"*) ;;
    *)
        rc="$HOME/.zshrc"
        [ "${SHELL##*/}" = "bash" ] && rc="$HOME/.bash_profile"
        line="export PATH=\"$PREFIX/bin:\$PATH\""
        if ! grep -qsF "$line" "$rc"; then
            printf '\n# Added by the kisetsu installer\n%s\n' "$line" >> "$rc"
            say "Added $PREFIX/bin to your PATH in $rc. Open a new terminal tab to use it."
        fi
        ;;
esac

say "Installed. Run:  kisetsu"
say "For your shell prompt or login:  kisetsu --line"
say "Uninstall:  rm \"$PREFIX/bin/kisetsu\""
