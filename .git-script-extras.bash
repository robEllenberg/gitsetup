#!/usr/bin/env bash

# Add the scripts directory next to this file to PATH
SCRIPTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/scripts"
export PATH="$PATH:$SCRIPTS_DIR"
