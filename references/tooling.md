# Tooling Reference

Use this reference when the onboarding task includes Graphify, Understand Anything, dashboards, or generated graph files.

Contents: [Tool Strategy](#tool-strategy) · [Graphify](#graphify) · [Understand Anything](#understand-anything) · [Restart Guidance](#restart-guidance)

## Tool Strategy

Use tools to discover; write stable conclusions to Markdown. Keep the commands behind a platform adapter so the repository does not become coupled to one coding agent.

- Graphify: relationship graph, query/path/explain, impact reconnaissance.
- Understand Anything: architecture knowledge graph, dashboard, guided tour, domain/onboarding/diff views.
- Markdown docs: the durable default entry point for future coding-agent sessions.

Do not run heavyweight tool workflows for every small feature. Use them when the docs are not enough or impact risk is unclear.

Use one reconnaissance tool at a time unless the task explicitly needs both:

| Need | Preferred tool | Output to retain |
| --- | --- | --- |
| Caller/dependency/impact range | Graphify | Stable impact conclusions in Markdown |
| Architecture/domain/onboarding view | Understand Anything | Project map and verified caveats in Markdown |
| Local or low-risk change | Markdown and source inspection | No generated graph required |

If a tool produces only structural results, label them as structural rather than semantic. Never combine two partial outputs into an unverified architectural claim.

## Platform Adapter

Resolve these values from the current host before using the examples below:

```bash
AGENT_HOME="${AGENT_HOME:-$HOME/.codex}"
UA_HOME="${UA_HOME:-$HOME/.understand-anything-plugin}"
UNDERSTAND_CMD="${UNDERSTAND_CMD:-/understand}"
GRAPHIFY_INSTALL_CMD="${GRAPHIFY_INSTALL_CMD:-graphify codex install}"
```

`AGENT_HOME` is only a default for Codex. Other agents should substitute their own instruction/skill directory. `UNDERSTAND_CMD` may be a slash command, executable, or documented manual procedure. If no adapter exists, continue with source inspection and state the fallback.

## Graphify

Check availability:

```bash
export PATH="$HOME/.local/bin:$PATH"
command -v graphify
graphify --help
```

Graphify currently requires Python 3.10 or newer. Check the runtime before installation:

```bash
command -v python3 && python3 --version
```

Install if missing only after the user has authorized installation. Prefer a pinned release or a reviewed, versioned installer URL. Do not pipe an unpinned branch directly into a shell:

```bash
if ! command -v uv >/dev/null 2>&1; then
  uv_installer="$(mktemp)"
  curl -LsSf https://astral.sh/uv/install.sh -o "$uv_installer"
  sed -n '1,220p' "$uv_installer"
  sh "$uv_installer"
  rm -f "$uv_installer"
fi
export PATH="$HOME/.local/bin:$PATH"
uv tool install graphifyy
$GRAPHIFY_INSTALL_CMD
```

After installing `uv`, re-run `command -v uv` in the current shell. If it is still unavailable, stop and report the required PATH change instead of assuming installation succeeded. Verify the installed CLI with `graphify --help`.

For CI or team-wide onboarding, pin `graphifyy` to a version that has been verified in that environment instead of silently taking the latest release.

Generate or refresh graph:

```bash
graphify update . --no-cluster
```

Query:

```bash
graphify query "question" --budget 1200
graphify path "node A" "node B"
graphify explain "node or concept"
```

Optional static tree HTML:

```bash
graphify tree --graph graphify-out/graph.json --output graphify-out/GRAPH_TREE.html --root "$PWD" --label "$(basename "$PWD")"
```

Open the generated file with the platform's native command:

```bash
case "${OSTYPE:-}" in
  darwin*) open graphify-out/GRAPH_TREE.html ;;
  linux*) xdg-open graphify-out/GRAPH_TREE.html ;;
  msys*|cygwin*) start "" graphify-out/GRAPH_TREE.html ;;
  *) printf 'Open graphify-out/GRAPH_TREE.html in a browser.\n' ;;
esac
```

Document:

- Where `graphify` is installed.
- Whether `graphify-out/graph.json` exists.
- Basic graph stats if easy to compute.
- Whether static HTML exists.
- That Graphify is mainly command-line/query based, not a permanent dashboard.

Ignore generated output unless the user asks otherwise:

```gitignore
graphify-out/
```

Do not add broad ignores for tool configuration files. The current `graphify codex install` command updates `AGENTS.md`; only ignore a generated path that the installed version actually creates.

## Understand Anything

Check availability:

```bash
ls -la "$UA_HOME" 2>/dev/null || true
ls -la "$AGENT_HOME/skills" 2>/dev/null | grep understand || true
```

Install if missing only after the user has authorized installation. Prefer a pinned release or a reviewed, versioned installer URL. The following upstream script is mutable; download and inspect it before execution:

```bash
ua_ref="${UA_REF:-main}" # Set UA_REF to a reviewed tag or commit for reproducible runs.
ua_installer="$(mktemp)"
curl -fsSL "https://raw.githubusercontent.com/Egonex-AI/Understand-Anything/$ua_ref/install.sh" -o "$ua_installer"
sed -n '1,260p' "$ua_installer"
bash "$ua_installer" "${UA_AGENT:-codex}"
rm -f "$ua_installer"
```

Common prerequisites:

```bash
corepack enable 2>/dev/null || true
if ! command -v pnpm >/dev/null 2>&1; then
  pnpm_installer="$(mktemp)"
  curl -fsSL https://get.pnpm.io/install.sh -o "$pnpm_installer"
  sed -n '1,220p' "$pnpm_installer"
  sh "$pnpm_installer"
  rm -f "$pnpm_installer"
fi
export PATH="${PNPM_HOME:-$HOME/.local/share/pnpm}/bin:$PATH"
node --version
pnpm --version
```

Re-run `command -v pnpm` after installation and report the required Node.js/pnpm versions if the command remains unavailable.

Build plugin packages if needed:

```bash
cd "$UA_HOME"
pnpm install --frozen-lockfile || pnpm install
pnpm --filter @understand-anything/core build
pnpm --filter @understand-anything/dashboard build
```

For first analysis, prefer the host's official Understand Anything command when available:

```text
$UNDERSTAND_CMD --language zh
```

If the current session cannot invoke newly installed skills directly, follow the installed UA skill files manually:

- `$UA_HOME/skills/understand/SKILL.md`
- `$UA_HOME/skills/understand-dashboard/SKILL.md`

Dashboard:

```bash
PROJECT_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
export PATH="${PNPM_HOME:-$HOME/.local/share/pnpm}/bin:$PATH"
cd "$UA_HOME/packages/dashboard"
GRAPH_DIR="$PROJECT_ROOT" pnpm exec vite --host 127.0.0.1
```

`PROJECT_ROOT` must be captured before changing directories. If the dashboard does not print a URL with a token, treat it as unavailable and continue with Markdown/source inspection.

Always share the full URL printed as `Dashboard URL: http://127.0.0.1:<port>/?token=<token>`. The token is required.

Document:

- `.understand-anything/knowledge-graph.json` path.
- Files/nodes/edges/layers/tour stats if generated.
- Dashboard launch command and token behavior.
- Any warnings, especially if the graph is structural-only rather than full semantic LLM analysis.

Ignore generated output unless the user asks otherwise:

```gitignore
.understand-anything/
```

## Restart Guidance

If tools or skills were installed during the current session:

- Current session can often use command-line tools immediately.
- Recommend restarting the current coding agent before future work so newly linked skills appear in new sessions.
- Do not block current progress just for a restart if commands and files are accessible.
