#!/usr/bin/env bash
# 脱敏过滤器（对应笔记 §5.6 的 perl -pe 脱敏行；v2.4 责任在门禁进程）
# 用法：  <命令输出> 2>&1 | scripts/redact.sh | tee artifact.log
#         echo 'api_key=SAMPLE_VALUE_AAA' | scripts/redact.sh
# 契约：从 stdin 读，stdout 输出脱敏后文本；绝不把原始输出交给 writer。
# 用 perl 而非 sed -E ...I：macOS 自带 BSD sed 不支持 GNU 的 I（忽略大小写）标志。

set -euo pipefail

# -CSD -Mutf8：让脚本内的中文键名按 UTF-8 解析、stdin/stdout 走 UTF-8 层。
# 缺这两个开关时中文键名（口令/密钥/密码）会 0 匹配——第一周自测已覆盖该场景。
perl -CSD -Mutf8 -pe '
  # 1) 键值型：token/key/password/secret/api_key/口令/密码/密钥 = 或 : 后的值
  s/\b(token|key|password|passwd|secret|api[_-]?key|口令|密码|密钥)\b([=:\s]+)([^\s,;]+)/$1$2<redacted>/ig;
  # 2) Bearer 头
  s/\b(bearer)\s+[A-Za-z0-9._\-]+\b/$1 <redacted>/ig;
  # 3) 常见 token 字面量（OpenAI / GitHub PAT / AWS AKID / JWT）
  s/\bsk-[A-Za-z0-9_-]{8,}\b/<redacted>/g;
  s/\bghp_[A-Za-z0-9]{8,}\b/<redacted>/g;
  s/\bAKIA[A-Z0-9]{8,}\b/<redacted>/g;
  s/\beyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\b/<redacted>/g;
'
