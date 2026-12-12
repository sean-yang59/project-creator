#!/usr/bin/env bash
# 一次性启用：git config core.hooksPath .githooks
# 用法：在目标仓库根目录执行  bash .githooks/configure.sh
set -euo pipefail
repo="$(git rev-parse --show-toplevel)"
cd "$repo"
git config core.hooksPath .githooks
chmod +x .githooks/pre-commit .githooks/post-merge scripts/redact.sh scripts/selftest.sh 2>/dev/null || true
echo "已启用：core.hooksPath=$(git config core.hooksPath)"
