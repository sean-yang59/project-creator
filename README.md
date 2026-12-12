# project-creator

交互式项目骨架生成器。输入项目名（中文自动转拼音）并选一个项目类型，即可在当前目录创建文件夹并初始化一套完整、可落地的项目骨架。

**自包含**：本仓库自带全部模板（`templates/`），运行时不依赖仓库外的任何数据文件。全局命令入口只是一条指向本仓库脚本的软链。

## 它做什么

1. 在当前目录创建以项目名命名的文件夹（中文 → 拼音 kebab-case，英文归一化）
   - `星烬公众号` → `xing-jin-gong-zhong-hao`，`My Cool App` → `my-cool-app`
2. 对话选择项目类型（8 选 1），每类技术栈已定死
3. 初始化骨架 = AI 开发操作系统骨架（justfile/脱敏/hook/V-R 提示词/metrics/specs/tasks）+ 该类型的语言级脚手架，并 `git init`、设置 `core.hooksPath=.githooks`

## 安装（首次使用）

全局命令入口是一次性安装的软链。任选其一：

```bash
# 方式 A：从本仓库根目录安装
./project-creator --install

# 方式 B：显式运行安装器
bash install.sh
```

安装后任意目录可用：

```bash
cd ~/任意目录
project-creator
# 项目名称 → 星烬公众号
# 类型序号   → 1
```

自检：

```bash
project-creator --check
```

## 依赖

工具本身依赖 `swift` / `python3` / `git`，均为 macOS 系统自带，无需 pip/npm 安装。`--check` 会逐项验证；若 `swift` 缺失，安装 Xcode 命令行工具：

```bash
xcode-select --install
```

> 生成的**目标项目**的技术栈依赖（pnpm、uv、just 等）不属于本工具依赖，按生成项目的 `PROJECT.md` 提示安装即可。

## 8 种定死的类型

| 序号 | 类型 | 默认技术栈 |
|---|---|---|
| 1 | Web 前端 SPA | Vite + React + TypeScript + pnpm + Vitest + ESLint/Prettier |
| 2 | Web 全栈 | Next.js(App Router) + TS + pnpm + Prisma(SQLite) + Vitest |
| 3 | 后端 API | Fastify + TS + pnpm + Vitest + Zod |
| 4 | CLI 工具 | TypeScript + tsup + pnpm + Vitest + Commander |
| 5 | Python 脚本/数据 | uv + Python + pytest + ruff + pyproject.toml |
| 6 | macOS 原生 | Swift + SwiftUI + SwiftData + SwiftPM(XCTest) |
| 7 | 静态内容站/博客 | VitePress + Markdown + pnpm |
| 8 | 空白 | 仅 AI 开发操作系统骨架，技术栈自填 |

## 目录结构

```
.
├── project-creator          # 主脚本（唯一逻辑源）
├── install.sh               # 安装器（建立全局软链）
├── templates/
│   ├── common/              # 通用骨架：justfile(注入点)、脱敏、hook、提示词、metrics 等
│   └── stacks/<type>/
│       ├── stack.conf       # 显示名/技术栈/依赖判断/门禁命令/gitignore
│       └── starter/         # 该类型的最小可运行脚手架（含占位符）
└── README.md
```

## 维护

- **改某类技术栈**：编辑 `templates/stacks/<type>/stack.conf`（`DEPS_READY` / `STACK_COMMANDS` / `INSTALL_HINT` / `GITIGNORE`）。
- **改通用骨架**：编辑 `templates/common/`，其中 `justfile` 的 `__DEPS_READY__` 与 `__STACK_COMMANDS__` 是注入点，勿删。
- **改交互流程**：编辑 `project-creator` 主脚本。
- **增/删类型**：在主脚本 `TYPES` 数组、菜单 case 中同步，并建对应 `templates/stacks/<type>/`。

## 模板占位符

生成时替换：`__PROJECT_NAME__`（原始名）、`__SLUG__`（拼音 kebab）、`__MODULE__`（下划线，Python 模块）、`__PASCAL__`（大驼峰，Swift 类型）。路径名与文件内容均会替换。

## 安全

- 仓库不含任何凭据、token、密钥、真实个人信息。
- 生成的项目是全新目录；同名目录存在时拒绝覆盖。
- 生成项目的证据文件（`metrics/evidence/*.log`）已在 .gitignore 中排除，避免误提交脱敏输出。
