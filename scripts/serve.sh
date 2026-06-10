#!/usr/bin/env bash
set -euo pipefail

export BUNDLE_PATH="${BUNDLE_PATH:-vendor/bundle}"
export BUNDLE_USER_HOME="${BUNDLE_USER_HOME:-$PWD/.bundle}"

if [ -z "${HOME:-}" ] || [ ! -w "$HOME" ]; then
  export HOME="$PWD/.bundle/home"
fi

mkdir -p "$BUNDLE_USER_HOME" "$HOME"

bundle exec jekyll clean
bundle exec jekyll serve --host 127.0.0.1 --port 4000
