# Documentation Templates

Use this reference when creating or improving project onboarding docs.

Contents: [Core Docs](#core-docs) · [Layered Docs Structure](#layered-docs-structure) · [Vibe Coding Docs](#vibe-coding-docs) · [Quality Bar](#quality-bar)

Prefer concise, practical docs that help future coding-agent sessions locate code and ship features. Do not write generic essays. Every document should answer “where do I work, what can break, and how do I verify?”

## Profile Selection Gate

Classify the repository before writing docs with `scripts/classify_repo.sh` (or an equivalent local check), then record the chosen profile in `docs/README.md`:

- `greenfield`: start with intent, architecture decisions, directory conventions, and a runnable verification loop. Add business and API analysis after code exists.
- `brownfield`: choose `minimal`, `standard`, or `full` from system size and risk, preserving existing project knowledge.
- `non_application`: if documentation is requested, declare `profile: non_application` and create only package/tooling documentation that has a real reader; do not create empty application layers.

Use the smallest profile that supports the next three likely changes. Re-evaluate the profile when the repository gains a new app, role, or integration.

As a maintenance budget, keep `minimal` to roughly four substantive docs, make every `standard` layer earn its place with a concrete reader or change type, and use `full` only when the risk or number of roles justifies the ongoing maintenance cost.

## Core Docs

Create fewer docs for small repos; use the layered set for multi-app, inherited, multi-role, or high-risk systems.

Choose one output profile before writing:

| Profile | Use when | Minimum output |
| --- | --- | --- |
| `minimal` | Small, single-app, low-risk repository | `AGENTS.md`, `docs/README.md`, overview/startup, and one development or risk note when needed |
| `standard` | Multi-module or inherited repository | Relevant `00`/`10`/`20`/`30`/`40` layers, without empty placeholders |
| `full` | Multi-app, multi-role, or high-risk repository | Complete layered set plus active requirement packs and archive |

Do not create a document just because it appears in the full profile. If a layer does not apply, record that decision in `docs/README.md`.

## Evidence and Updates

For every material conclusion, include a compact provenance note when practical:

```markdown
> Evidence: `path/to/file` or verified command; checked YYYY-MM-DD; confidence: verified | inferred | unknown.
```

When updating existing docs, preserve manually authored sections, prefer additive edits, and update stale conclusions instead of creating duplicate pages. Keep generated graph output out of committed docs unless the user explicitly requests it.

## Layered Docs Structure

For substantial projects, prefer this shape. Localize directory and file names to the user or repo language, but keep numeric prefixes because they encode read order.

```text
docs/
├── README.md
├── 00-项目总览/
│   ├── README.md
│   ├── 项目总览.md
│   ├── 环境与启动.md
│   └── 术语表.md
├── 10-开发指南/
│   ├── README.md
│   ├── 开发工作流.md
│   ├── 知识沉淀规则.md
│   └── AI辅助工具.md
├── 20-业务与数据/
│   ├── README.md
│   ├── 功能到代码索引.md
│   ├── 业务流程.md
│   └── 数据模型.md
├── 30-端分析/
│   ├── README.md
│   └── <subproject>分析.md
├── 40-接口与风险/
│   ├── README.md
│   ├── 接口映射.md
│   └── 缺失模块清单.md
├── 50-需求文档/
│   ├── README.md
│   └── YYYY-MM-DD-需求名/
│       ├── README.md
│       └── 01-需求来源与总览.md
└── 90-记录归档/
    ├── README.md
    └── 需求记录.md
```

Directory roles:

- `00`: project identity, environment, startup, glossary.
- `10`: how future coding-agent sessions should work, validate, and persist knowledge.
- `20`: business/data concepts and natural-language feature locating.
- `30`: per-app, per-service, or per-package implementation analysis.
- `40`: API coverage, missing modules, integration risks, external/private dependencies.
- `50`: one directory per new requirement, with source, scope, split, acceptance, and current code checks.
- `90`: historical notes, migrated old docs, completed requirement logs, and archived entry points.

For small repos, keep `docs/README.md` plus 1-4 topical docs and mention that the layered structure was intentionally collapsed.

For greenfield repositories, `00-项目总览/架构决策.md` (or a localized equivalent) is the preferred place for initial technology and structure decisions. It is optional for brownfield repositories and should not be created as an empty placeholder.

An architecture decision entry should stay short and state the decision, context, alternatives, consequences, and status:

```markdown
## ADR-001: <decision>
- Status: proposed | accepted | superseded
- Context: why this decision is needed
- Decision: what will be used or enforced
- Alternatives: options considered and why they were rejected
- Consequences: expected benefits, costs, and rollback trigger
```

### `docs/README.md`

Include:

- Read order.
- Table of layered directories and when to read them.
- Table of direct links to the most commonly used docs.
- AI graph/dashboard opening instructions if tools were configured.
- Current most important conclusions.
- Requirements for future coding-agent sessions.

### Directory `README.md` Files

Include:

- The purpose of the layer.
- Links to every file in that directory.
- A short “when to read this” note for each file.
- Cross-links to adjacent layers when useful.

### `AGENTS.md`

Include:

- Repo/subproject structure.
- Git branch and remote conventions.
- Environment and validation commands.
- Doc entry points.
- Tool usage rules.
- Requirement to write stable findings back to docs.
- Generated-output ignore rules.
- Existing instructions must be merged, not replaced; keep project-specific commands and policies intact.

### Project Overview

Include:

- One-sentence project identity.
- Subprojects and roles.
- Tech stack and scaffold/framework assumptions.
- Main business lines.
- Current coverage and biggest risks.

### Environment and Startup

Include:

- Required runtimes and package managers.
- Per-subproject install/build/serve commands.
- Known dependency blockers.
- Proxy notes.
- Dockerfile/runtime notes.
- Minimal verification commands.

### Per-Subproject Analysis

For each app/service:

- Basic role.
- Tech stack.
- Entry points.
- Route/menu mechanism.
- Request/auth mechanism.
- Main modules/pages/controllers.
- Development entry points.
- Known risks.

## Vibe Coding Docs

### Feature-to-Code Index

Purpose: map natural-language feature requests to code.

Columns:

| Feature keywords | Frontend page | API entry | Backend entry | Notes |

Good rows include login, home, order, user management, course, payment, upload, settings, and any domain-specific terms.

### Business Flow

Purpose: explain how roles and apps connect.

Include:

- Role table.
- Main flow per role/app.
- Cross-app object table.
- Hints for common change types.

### Data Model

Purpose: prevent entity confusion.

Include:

- Module/entity table.
- Core table names.
- Key fields and status fields.
- Inferred relationships.
- Warnings about similarly named entities.

### API Mapping

Purpose: determine whether frontend API calls are covered by current backend.

Columns:

| Frontend module | Endpoint prefix | Backend controller/module | Status | Risk |

Mark:

- covered
- partial
- missing
- path mismatch
- external/private dependency

### Missing Modules

Purpose: avoid inventing missing backend code.

Include:

- Existing backend modules.
- Missing frontend-called modules.
- High-risk gaps.
- Covered interfaces.
- Strategy: find missing repo, ask user, or implement full backend slice.

### Development Workflow

Purpose: future coding-agent execution rules.

Include:

- How user can phrase vague requirements.
- Fixed read order.
- Frontend locating workflow.
- Backend locating workflow.
- Scaffold integration rules.
- Missing-interface handling.
- What is safe to do before backend dependencies work.
- What to update after each requirement.
- How to handle an unavailable tool or blocked private dependency.

### Knowledge Persistence Rules

Purpose: balance docs and tools.

Include:

- Markdown as long-term memory.
- Graphify/UA as on-demand reconnaissance.
- When to use only Markdown.
- When to call Graphify.
- When to call UA.
- What findings must be written back.
- When a dedicated skill is worth creating.

### AI Tooling

Purpose: operational tool reference.

Include:

- Installed paths.
- Verification commands.
- Generated graph paths.
- Dashboard commands and token notes.
- Restart guidance.
- Strategy: docs first, tools when needed.

### Requirements Log

Purpose: keep completed work discoverable. For substantial new requirements, create a requirement pack under `docs/50-需求文档/YYYY-MM-DD-需求名/` instead of only adding a log entry.

## Quality Bar Checklist

Before delivery, confirm that:

- `docs/README.md` states the read order, selected profile, current conclusions, and future-session rules.
- Each numbered layer has a README that links to the files in that layer, while the root index links to the layer entry points.
- Material conclusions carry an evidence source and confidence when practical.
- Local Markdown links resolve, generated analysis output is ignored, and validation commands are recorded.
- Omitted layers are explained instead of represented by empty placeholder files.

Template:

```markdown
## YYYY-MM-DD Requirement Title

### Requirement

### Impact Scope

### Files Changed

### Verification

### Result and Remaining Risks
```

### Requirement Pack

Purpose: make a new requirement reviewable before implementation and reconstructable afterward.

Recommended files:

- `README.md`: package index, status, owner/user request, and current conclusion.
- `01-需求来源与总览.md`: original request, goals, non-goals, assumptions.
- `02-...md`, `03-...md`: domain slices, flows, interface changes, UI changes, or implementation breakdown.
- `实施拆分与验收清单.md`: steps, acceptance checks, validation commands.
- `当前代码与测试环境核对结论.md`: what was verified against source/runtime and what remains inferred.

Use numbered files when order matters. Keep names domain-specific rather than generic when the requirement has clear slices.

Before finishing, run the bundled `scripts/validate_onboarding.sh <repo-root>`; treat failures as release-blocking until resolved or explicitly documented. On native Windows, use Git Bash/WSL or an equivalent local checker. Do not claim backend builds pass if private dependencies block them, and clearly distinguish static-code inference from verified runtime truth.
