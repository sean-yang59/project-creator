# AI 辅助开发操作系统 · 第 1 周脚本骨架

> 依据：笔记 `00_System/03_AI辅助开发操作系统.md`（v2.5，2026-12）§11「第一周：只建验证器」。
> 本骨架严格沿用笔记约定：**入口锁定 just、脱敏责任在门禁进程、证据不可写方产生、V/R 独立只读、归档由 hook 自动触发**。
> 技术栈无关：`<按项目填>` 为替换点，只改 `justfile` 的技术栈命令区，包装层不动（§5.6）。

## 文件清单与条款映射

| 文件 | 交付物 | 笔记条款 | 第 1 周验收 |
|---|---|---|---|
| `justfile` | 门禁唯一真源 | §5.6 | `just --list` 可发现；`just check T-001` 通过；`SHOW_FAIL=1` 时非零退出 |
| `scripts/redact.sh` | 脱敏过滤器 | §5.6、§4 阶段5 | 输出先脱敏再落盘为 artifact（文件名+头部含时间戳与 commit hash） |
| `.githooks/post-merge` | 归档 hook | §4「归档的具体动作」、§11 | 合并成功即归档；失败即 `FAIL:` 非零退出，阻断阶段 8 发布 |
| `.githooks/pre-commit` | 早拦（附赠） | §5.6 | 调用 `just check`，不复制门禁命令 |
| `prompts/V-验证者开场.md` | V 开场 + 隔离自检 | §8.4、§4 阶段5、§5.4 | 只读、不带 writer 上下文、只说「第 N 条 + 证据 + 通过/不通过」 |
| `prompts/R-评审者开场.md` | R 开场 + 隔离自检 | §5.7、§8.4 | 只读、`文件:行号+问题+严重度`、存在未决 P0/P1 则闸 3 不通过 |
| `metrics/baseline.json` | 固定样本功能占位 | §5.9、§9 | 首月锁定一个样本功能后填实 |
| `decisions.md` | 决策记录骨架 | §5.2 | hook 自动追加归档决策 |
| `scripts/selftest.sh` | 第一周自测 | §11 | 在临时仓库逐条验证以上四点 |

## 落地到目标项目

1. 安装 just：`brew install just`
2. 把本目录内容拷到目标仓库根目录（保留 `justfile`、`.githooks/`、`scripts/`、`prompts/`、`metrics/`、`specs/`、`tasks/`、`deploy/releases/`、`decisions.md`）
3. 启用 hook（在目标仓库根执行）：`bash .githooks/configure.sh`
   - 等价于 `git config core.hooksPath .githooks` + 给脚本加执行权限
4. 替换 `justfile` 中「技术栈命令区」的占位行为真实命令；删除骨架自测段
5. 填实 `metrics/baseline.json`（锁定样本功能）与 `specs/`、`tasks/` 下的真实文件

## 自测（第一周每条都要「确认」）

```bash
cd <目标仓库>
bash scripts/selftest.sh
```

自测在临时 git 仓库进行，不污染真实项目，逐条检查：
- 脱敏：明文 token/key/password 不出现在输出中
- 门禁：`just --list` 可发现 `check`；`just check T-001` → exit 0；`SHOW_FAIL=1 just check T-001` → exit 1 且 artifact 含 `FAIL:`
- artifact：文件名与内容头部均含时间戳与 commit hash
- hook：成功路径归档快照 + 追加决策；缺版本号时 `FAIL:` 非零退出
- V/R：两份提示词齐备

未安装 just 时门禁项会 SKIP，其余项照常验证。

## 关键边界（别踩）

- **hook 非零退出不会回滚 git merge**。这里的「阻断发布」是流程约定：失败时打印 `FAIL:`，阶段 8 不得继续，人工修复后重跑归档（§4）。
- **writer 只写 artifact 路径**，不接触原始输出、不写「输出摘要」；脱敏在门禁进程完成（§4 阶段5、§5.10）。
- **V/R 隔离靠自检**：开新会话先问「上一条决策是什么？」——答得出就是未隔离，重开（§4 阶段5）。
- **不要在第一次就做**：多 agent 编排、自动合并、装一堆 skill、追新工具（§11）。

## 待你补的占位

- `justfile`：4 条技术栈命令（fmt / static / unit / lint）
- `metrics/baseline.json`：锁定日期、样本功能、三个计数
- `specs/<功能>.md`、`tasks/T-001.md`：真实内容（task 需含 `## 版本号` 与 `specs/...md` 路径，hook 依赖这两处）
