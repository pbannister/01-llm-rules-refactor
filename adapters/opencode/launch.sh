#!/bin/sh
set -eu
export XDG_CONFIG_HOME="$1"
shift
exec opencode --standalone "$@"
