#!/bin/bash
# build.sh — build StorageMenuBar from source and install to /Applications.
# Needs the Xcode command line tools (xcode-select --install).
set -euo pipefail
cd "$(dirname "$0")"
./bundle.sh
ditto -c -k --keepParent dist/StorageMenuBar.app dist/StorageMenuBar.zip
shasum -a 256 dist/StorageMenuBar.zip > dist/StorageMenuBar.zip.sha256
./install.sh --zip dist/StorageMenuBar.zip --sha256 dist/StorageMenuBar.zip.sha256
