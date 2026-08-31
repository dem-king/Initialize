# 项目长期记忆

## 项目性质

本工作区不是应用代码仓库，而是一个 **Agent Skill 包**：`project-onboarding-vibe`。

用途：为编码 Agent 提供"接手陌生仓库"的标准作业流程 —— 把稳定认知沉淀为分层 Markdown 文档，
让后续会话读文档而非重扫仓库；Graphify / Understand Anything 仅作按需侦察工具。

## 文件构成

| 文件 | 作用 |
| --- | --- |
| `SKILL.md` | 主入口。frontmatter（name/description）+ 操作模型、6 步工作流、决策规则、27 项交付清单 |
| `references/tooling.md` | Graphify 与 Understand Anything 的检测/安装/查询/看板命令，以及 gitignore 与重启建议 |
| `references/doc-templates.md` | docs 分层目录（00~90）模板、各文档应含内容、质量门禁 |
| `agents/openai.yaml` | Codex 侧 UI 元数据：display_name、short_description、default_prompt |

## 核心设计

- 三层分工：Markdown = 长期记忆；Graphify = 关系/影响面侦察；UA = 架构图谱与看板。
- 默认顺序：先读文档，仅当文档不足、模块陌生、影响面不明时才调工具。
- 文档目录用数字前缀编码阅读顺序：00 总览 / 10 开发指南 / 20 业务与数据 / 30 端分析 /
  40 接口与风险 / 50 需求文档 / 90 记录归档，另在仓库根写 `AGENTS.md`。

## 已知待改进点（2026-08-30 首次通读发现）

1. 强绑定 Codex：`graphify codex install`、`~/.codex/skills`、`.codex/hooks.json`、
   `/understand --language zh`、文中大量 "future Codex sessions"。移植到 WorkBuddy 需替换。
2. `references/tooling.md` 用 `xdg-open`（Linux 命令），在 macOS 应为 `open`。
3. `uv tool install graphifyy` 包名含双 y，需核实是否拼写错误。
4. 交付清单 27 项，对小仓库偏重；"可合并"的提示位置在清单之后，容易被照抄全建。
5. 无 `scripts/` 目录，纯提示词型 skill；"检查 Markdown 链接"是硬性质量门禁但无脚本支撑，易漏做。
6. 当前未安装到 `~/.codex/skills/` 或 `~/.workbuddy/skills/`，也未初始化 git，属草稿状态。
