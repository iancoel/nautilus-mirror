#!/bin/sh

if [ "$1" = "get-vcs" ]; then
  # Use `uv-dynamic-versioning` to get the version of the code.

  if command -v uv-dynamic-versioning >/dev/null 2>&1; then
    # use the one in the path
    cd "$MESON_SOURCE_ROOT" && uv-dynamic-versioning
  elif command -v uvx >/dev/null 2>&1; then\
    # If not, and `uvx` available, use the one dynamically.
    cd "$MESON_SOURCE_ROOT" && uvx uv-dynamic-versioning
  else
    echo "version.sh: neither uv-dynamic-versioning nor uv found in PATH" >&2
    exit 1
  fi
elif [ "$1" = "set-dist" ]; then
  $MESONREWRITE --sourcedir="$MESON_PROJECT_DIST_ROOT" kwargs set project / version "$2"
else
  exit 1
fi
