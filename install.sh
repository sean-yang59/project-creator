#!/usr/bin/env bash
# project-creator 安装器：建立全局命令软链，然后自检。
# 可重复运行（幂等）。
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MAIN="$SCRIPT_DIR/project-creator"

echo "== project-creator 安装 =="
echo "源脚本：$MAIN"
[ -f "$MAIN" ] || { echo "错误：找不到主脚本 $MAIN" >&2; exit 1; }
chmod +x "$MAIN"

# 建立全局软链；若已存在且指向别处则不覆盖
"$MAIN" --install

echo
echo "== 自检 =="
"$MAIN" --check
echo
echo "完成。运行 'project-creator' 开始创建项目；用 'project-creator --help' 查看全部命令。"
