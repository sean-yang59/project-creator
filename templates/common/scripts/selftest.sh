#!/usr/bin/env bash
# 第一周自测：逐条验证 §11「只建验证器」的四个可判定验收点。
# 在临时 git 仓库里跑，不污染你的真实项目。用法：bash scripts/selftest.sh
set -uo pipefail

BASE="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf -- "$TMP"' EXIT

cp -R "$BASE"/. "$TMP"/
cd "$TMP"
git init -q && git config user.email selftest@local && git config user.name selftest
chmod +x scripts/redact.sh .githooks/post-merge

printf '# T-001 骨架自测\n\n## 验收\n1. 测试点\n' > specs/T-001.md
printf '# T-001\n\n## 版本号\nv1.0.0\n\nspec: specs/T-001.md\n' > tasks/T-001.md
printf '# T-002\n\n## 版本号\n（故意留空以测失败路径）\n' > tasks/T-002.md
git add -A && git commit -qm init

pass=0; failn=0
ok()   { echo "  PASS  $1"; pass=$((pass+1)); }
bad()  { echo "  FAIL  $1"; failn=$((failn+1)); }

echo "=== 1. 脱敏过滤器（§5.6） ==="
red="$(printf 'api_key=SAMPLE_VALUE_AAA\npassword: SAMPLE_VALUE_BBB\ntoken: SAMPLE_VALUE_CCC\n' | scripts/redact.sh)"
printf '%s\n' "$red" | grep -q '<redacted>' && ok "输出含 <redacted>" || bad "输出含 <redacted>"
printf '%s\n' "$red" | grep -qE 'SAMPLE_VALUE_AAA|SAMPLE_VALUE_BBB|SAMPLE_VALUE_CCC' && bad "明文泄漏" || ok "明文已掩码"
# 中文键名回归用例：perl 缺 -CSD -Mutf8 时此处会 0 匹配
red_cn="$(printf '口令: ZZZZZZZZZZ\n密钥=YYYYYYYYYY\n密码: WWWWWWWWWW\n' | scripts/redact.sh)"
[ "$(printf '%s\n' "$red_cn" | grep -c '<redacted>')" -eq 3 ] && ok "中文键名（口令/密钥/密码）已掩码" || bad "中文键名已掩码"

echo "=== 2. 门禁入口（just check / just --list，§5.6） ==="
if command -v just >/dev/null 2>&1; then
  just --list 2>&1 | grep -q 'check' && ok "just --list 可发现 check" || bad "just --list 可发现 check"
  just check T-001 >/dev/null 2>&1 && ok "just check T-001 通过路径 exit 0" || bad "just check T-001 通过路径 exit 0"
  art="$(find metrics/evidence -name 'T-001-*.log' | head -1)"
  [ -n "$art" ] && ok "生成证据 artifact：$(basename "$art")" || bad "生成证据 artifact"
  head -1 "$art" 2>/dev/null | grep -qE '^# [0-9]{12} ' && ok "artifact 头部含时间戳与 commit" || bad "artifact 头部含时间戳与 commit"

  SHOW_FAIL=1 just check T-001 >/dev/null 2>&1 && bad "SHOW_FAIL=1 应非零退出" || ok "SHOW_FAIL=1 非零退出"
  art_fail="$(find metrics/evidence -name 'T-001-*.log' | tail -1)"
  grep -q '^FAIL:' "$art_fail" 2>/dev/null && ok "失败 artifact 含 FAIL: 行" || bad "失败 artifact 含 FAIL: 行"
else
  echo "  SKIP  未安装 just（brew install just 后重跑）"
fi

echo "=== 3. post-merge 归档 hook（§4 阶段 7） ==="
TASK_ID=T-001 .githooks/post-merge >/dev/null 2>&1 && ok "hook 成功路径 exit 0" || bad "hook 成功路径 exit 0"
[ -f deploy/releases/v1.0.0/spec-snapshot.md ] && ok "spec 快照落盘 deploy/releases/v1.0.0/" || bad "spec 快照落盘"
grep -q '归档 T-001' decisions.md && ok "决策已追加 decisions.md" || bad "决策已追加 decisions.md"

TASK_ID=T-002 .githooks/post-merge >/dev/null 2>&1 && bad "缺版本号时 hook 应非零退出" || ok "缺版本号时 hook 非零退出"

echo "=== 4. V/R 提示词存在 ==="
[ -f prompts/V-验证者开场.md ] && [ -f prompts/R-评审者开场.md ] && ok "V/R 开场提示词齐备" || bad "V/R 开场提示词齐备"

echo
echo "结果：PASS=$pass FAIL=$failn"
[ "$failn" -eq 0 ] || exit 1
