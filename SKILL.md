---
name: project-onboarding-vibe
description: Reusable repository onboarding workflow for coding agents. Use when an agent needs to take over an unfamiliar codebase, initialize project knowledge for future natural-language feature work, create a layered docs structure with indexes and requirement packs, install or verify Graphify and Understand Anything, decide what belongs in docs versus graph tools, or create/update AGENTS.md for a newly inherited project.
---

# Project Onboarding Vibe

Use this skill to turn an unfamiliar repository into a maintainable, vibe-coding-ready project: stable knowledge goes into Markdown, Graphify/Understand Anything provide on-demand code intelligence, and future agents can start from docs instead of rescanning the whole repo. Keep the output proportional to the repository size and preserve existing project knowledge. The workflow is host-neutral; Codex-specific commands are only one platform adapter.

## Operating Model

- Treat Markdown as long-term memory.
- Treat Graphify as code relationship and impact-range reconnaissance.
- Treat Understand Anything as project-map and architecture/dashboard reconnaissance.
- Do not call tools for every future request. First read docs; call tools when the docs are insufficient, the module is unfamiliar, or impact risk is high.
- Write user-facing docs in the user’s language. If the user is Chinese or the repo docs are Chinese, write Chinese docs.

## Entry Triage

Run the bundled `scripts/classify_repo.sh <repo-root>` before choosing a workflow. Resolve `scripts/` relative to this skill's installation directory, not the target repository. It reports one of three states:

- `greenfield`: little or no application code; establish intent, decisions, conventions, and a minimal validation loop first.
- `brownfield`: an existing application or inherited repository; discover and document the current system before changing it.
- `non_application`: a skill, library-only metadata package, documentation set, or tooling repository; do not force an application onboarding skeleton onto it.

The classifier is a routing aid, not authority. Override it when direct inspection provides stronger evidence, and record the reason in `docs/README.md` or the task notes.

## Workflow

1. Classify and inspect the repo shape and git state.
   - Run `scripts/classify_repo.sh` first, then identify subprojects, tech stacks, package managers, backend/frontend split, generated files, and current branch.
   - Read existing `AGENTS.md`, `README.md`, and `docs/` before creating or changing documentation.
   - Do not delete user changes or generated analysis outputs unless explicitly asked.

2. Verify or install project-intelligence tools.
   - Read [references/tooling.md](references/tooling.md) when installing, validating, launching, or documenting Graphify/Understand Anything.
   - Prefer already installed commands and existing graphs. Generate or refresh graphs only when useful.
   - Installation requires explicit user authorization. If a tool is unavailable or installation fails, continue with source inspection and record the limitation; never present inferred results as verified tool output.

3. Build first-pass project understanding.
   - Use source inspection, manifests, routes, API files, controllers, services, entities, and existing docs.
   - Use Graphify/UA to accelerate broad discovery, then convert reusable conclusions into Markdown.
   - For `greenfield`, document product intent, initial architecture decisions, directory conventions, and the first runnable slice; defer relationship graphs until there is meaningful code.
   - For `non_application`, document the package purpose and usage contract only when requested; skip application-specific business, API, and per-app analysis layers.

4. Generate durable docs.
   - Read [references/doc-templates.md](references/doc-templates.md) before creating or updating a docs set.
   - Select an output profile before writing: `minimal` for small single-app repos, `standard` for multi-module or inherited repos, and `full` for multi-app, multi-role, or high-risk systems. Record the selected profile and rationale in `docs/README.md` before adding files.
   - Prefer a layered docs system for multi-app or inherited projects: root index, overview, development guide, business/data, per-app analysis, API/risk, requirement packs, and archive.
   - Use numbered directory prefixes so future sessions have a stable read order. Localize names to the project language, for example `00-项目总览/`, `10-开发指南/`, `20-业务与数据/`, `30-端分析/`, `40-接口与风险/`, `50-需求文档/`, `90-记录归档/`.
   - For small repos, merge related topics into fewer files while preserving the same read order in `docs/README.md`.
   - For `greenfield`, prefer `AGENTS.md`, `docs/README.md`, `00-项目总览/` (including architecture decisions), and `10-开发指南/`; add `20`/`30`/`40` only after the corresponding code exists.
   - When updating existing docs, make additive edits, preserve manually written sections, and record the date, evidence source, and confidence (`verified`, `inferred`, or `unknown`) for material conclusions.

5. Update agent instructions.
   - Add or update `AGENTS.md` with repo structure, branch/remote conventions, validation commands, doc entry points, tool rules, and “stable knowledge goes back to docs.”
   - Keep generated tool outputs ignored unless the user explicitly wants them committed.
   - Merge into an existing `AGENTS.md`; do not replace project-specific instructions or duplicate an existing section.

6. Validate the onboarding layer.
   - Check Markdown links.
   - Confirm generated docs are indexed from `docs/README.md`.
   - Run the bundled `scripts/validate_onboarding.sh <repo-root>`, then manually review any index or localized-link warnings it cannot prove deterministically. On native Windows, use Git Bash/WSL or perform the same checks with available local tooling.
   - Verify Graphify/UA commands or dashboards only if they were installed or claimed usable.
   - Report tool limitations honestly.

## Decision Rules

Choose reconnaissance with this precedence:

| Situation | Action |
| --- | --- |
| Repository is `greenfield` and has no meaningful dependency graph | Use source intent, manifests, and decision records; do not generate an empty graph. |
| Repository is `non_application` | Use only the docs and checks relevant to that package; skip app-specific layers. |
| Docs locate the change and the request is low-risk/local | Use Markdown only. |
| Docs locate the change but shared code, auth, entities, public utilities, or broad impact are involved | Use Graphify for callers, dependencies, and impact range. |
| The repo/module is unfamiliar, cross-cutting, or needs architecture/domain flow/onboarding views | Use Understand Anything when available; otherwise use source inspection and record the fallback. |
| A code change has happened | Refresh Graphify only when the graph is used by the project or the change affects documented relationships. |
| The user explicitly asks for UA, a dashboard, a project graph, or a first full analysis | Use the requested tool, subject to availability and authorization. |

Consider a project-specific skill later only when:
- The same workflow must be reused across many repositories.
- `AGENTS.md` and docs become too long for a single project.
- There are reusable scripts/templates beyond documentation and tool commands.

## Deliverables Checklist

When doing full onboarding, aim to leave:

- `AGENTS.md`
- `docs/README.md`
- `docs/00-项目总览/README.md` or localized equivalent
- `docs/00-项目总览/项目总览.md` or `Project Overview.md`
- `docs/00-项目总览/环境与启动.md` or environment/startup equivalent
- `docs/00-项目总览/术语表.md` or glossary equivalent when domain terms matter
- `docs/10-开发指南/README.md` or localized equivalent
- `docs/10-开发指南/开发工作流.md` or development workflow equivalent
- `docs/10-开发指南/知识沉淀规则.md` or knowledge persistence equivalent
- `docs/10-开发指南/AI辅助工具.md` or AI tooling equivalent
- `docs/20-业务与数据/README.md` or localized equivalent
- `docs/20-业务与数据/功能到代码索引.md` or feature-to-code index equivalent
- `docs/20-业务与数据/业务流程.md` or business flow equivalent
- `docs/20-业务与数据/数据模型.md` or data model equivalent
- `docs/30-端分析/README.md` or localized equivalent
- Per-subproject analysis docs under `docs/30-端分析/` or equivalent
- `docs/40-接口与风险/README.md` or localized equivalent
- `docs/40-接口与风险/接口映射.md` or API mapping equivalent
- `docs/40-接口与风险/缺失模块清单.md` or missing modules/risk equivalent
- `docs/50-需求文档/README.md` or requirement-pack index equivalent
- Per-requirement directories like `docs/50-需求文档/YYYY-MM-DD-需求名/`
- `docs/90-记录归档/README.md` or archive index equivalent
- `docs/90-记录归档/需求记录.md` or requirements/change log equivalent

Only create docs that fit the project. Use these profiles:

- `minimal`: `AGENTS.md`, `docs/README.md`, one overview/startup doc, and one development/risk doc when applicable.
- `standard`: the `00`, `10`, `20`, `30`, and `40` layers needed by the repository; add a requirement pack only for an active requirement.
- `full`: the complete checklist above, including `50` and `90`, for multi-app, multi-role, inherited, or high-risk systems.

Treat `minimal` as a hard default for small repositories (usually no more than four substantive docs). A `standard` or `full` profile needs an explicit rationale in `docs/README.md`, such as multiple deployable apps, roles, integrations, or elevated operational risk.

If the repository does not have a matching concept, omit the document and explain the omission in `docs/README.md`.

## Platform Adapter

Keep the workflow portable across coding agents. Resolve host-specific paths, slash commands, dashboard launchers, and instruction-file names through the host's adapter. The repository contract is the same: read docs first, use reconnaissance on demand, preserve user-authored instructions, and write stable findings back to Markdown. Do not copy Codex-only paths or commands into project docs unless that repository explicitly depends on Codex.
