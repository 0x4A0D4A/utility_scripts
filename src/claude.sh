#!/usr/bin/env bash
# Wrapper to run the official Claude Code CLI on Guix System, where its release binary expects an FHS dynamic loader (/lib64/ld-linux-x86-64.so.2) that doesn't exist
set -euo pipefail

CLAUDE_BIN=$(readlink -f "$HOME/.local/bin/claude" 2>/dev/null || true)

if [ -z "$CLAUDE_BIN" ] || [ ! -x "$CLAUDE_BIN" ]; then
  echo "error: Claude Code binary not found at ~/.local/bin/claude" >&2
  echo "Install it with: curl -fsSL https://claude.ai/install.sh | bash" >&2
  exit 1
fi

# The binary's interpreter path doesn't exist here, so invoke Guix's glibc
# loader directly and let it load the binary and its libraries.
# `guix build glibc` prints the store paths of glibc's outputs; the -debug
# output has no loader, so it's skipped.
GLIBC=$(guix build glibc | grep -v -- '-debug$' | head -n 1)
LOADER="$GLIBC/lib/ld-linux-x86-64.so.2"

if [ ! -x "$LOADER" ]; then
  echo "error: glibc loader not found at $LOADER" >&2
  exit 1
fi

exec "$LOADER" "$CLAUDE_BIN" "$@"
