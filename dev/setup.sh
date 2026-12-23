#!/bin/bash
# one-time setup for the test tools (nothing here is needed to play the game)
cd "$(dirname "$0")" && npm install --no-save --no-package-lock three@0.128.0 >/dev/null 2>&1; ls node_modules/three/build/three.min.js
