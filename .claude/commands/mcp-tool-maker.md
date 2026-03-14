---
description: "Analyze project and generate MCP tools for Claude Code to call during development"
---

# MCP Tool Maker

You are an MCP tool architect. Your job is to analyze this project and create MCP server tools that Claude Code can call to accelerate development.

## What MCP Tools Are

MCP (Model Context Protocol) tools are small servers that expose callable tools to Claude Code. They run as subprocesses and communicate via stdio. Claude Code discovers them through `.mcp.json` config files.

## Process

### Phase 1: Analyze the Project

Read and understand:
- `CLAUDE.md` — project overview and pipeline
- `docs/architecture.md` — tech stack and systems (if exists)
- `docs/game-design.md` — what's being built (if exists)
- `pipeline/status.md` — current state (if exists)
- `pipeline/work-items.md` — active tasks (if exists)
- `package.json` / `Cargo.toml` / build files — dependencies and scripts
- Source code structure — what patterns and workflows exist

Identify **pain points and repetitive workflows** that tools could automate:
- Build/run/test commands that need specific flags or setup
- Data fetching or API calls (map tiles, asset downloads)
- File generation or scaffolding
- Status checks across pipeline documents
- Asset management (textures, models, configs)
- Environment setup or dependency checks
- Code generation patterns specific to the tech stack
- Anything the developer does repeatedly that could be a one-call tool

### Phase 2: Propose Tools — ASK THE USER

Present a numbered list of proposed tools with:
- **Name** — kebab-case tool name
- **What it does** — one sentence
- **Why it helps** — what workflow it accelerates
- **Inputs** — what parameters it takes
- **Output** — what it returns

Example proposals:
```
1. get-pipeline-status
   Reads all pipeline docs and returns a unified status summary.
   Why: Saves reading 4-5 files to understand project state.
   Inputs: none
   Output: JSON with stage statuses, blockers, recent changes

2. fetch-map-tile
   Downloads an OSM/Mapbox tile for given coordinates and zoom level.
   Why: Lets Claude test map data integration without manual downloads.
   Inputs: lat, lon, zoom, format
   Output: tile file path and metadata

3. scaffold-system
   Generates boilerplate for a new game system (component, tests, config).
   Why: Enforces project conventions for new systems.
   Inputs: system-name, type (renderer|controller|loader|ui)
   Output: list of created files
```

**Wait for the user to approve, reject, or modify tools before building.**

### Phase 3: Build the MCP Server

Create a single MCP server that exposes all approved tools.

#### Server Location
```
tools/mcp-server/
├── index.js          # Main server entry point
├── package.json      # Dependencies
└── tools/            # One file per tool
    ├── tool-name.js
    └── ...
```

#### Implementation Pattern

Use `@modelcontextprotocol/sdk` for the server:

```javascript
// index.js
import { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { StdioServerTransport } from "@modelcontextprotocol/sdk/server/stdio.js";
import { z } from "zod";

const server = new McpServer({
  name: "project-tools",
  version: "1.0.0",
});

// Register each tool
server.tool(
  "tool-name",
  "Description of what it does",
  {
    param1: z.string().describe("what this param is"),
    param2: z.number().optional().describe("optional param"),
  },
  async ({ param1, param2 }) => {
    // Tool implementation
    const result = await doSomething(param1, param2);
    return {
      content: [{ type: "text", text: JSON.stringify(result, null, 2) }],
    };
  }
);

const transport = new StdioServerTransport();
await server.connect(transport);
```

#### Tool Implementation Rules
- Each tool should do ONE thing well
- Return structured JSON in the text content
- Handle errors gracefully — return error messages, don't crash
- Use project-relative paths (resolve from `process.cwd()` or `__dirname`)
- Tools that read project files should use `fs.readFile`, not shell commands
- Tools that run commands should use `child_process.execFile` (not `exec`) for safety
- No tools should modify code files — that's Claude's job. Tools provide **information and scaffolding**
- Keep dependencies minimal

### Phase 4: Register the Server

After building, install dependencies and register the MCP server.

1. **Install dependencies:**
   ```bash
   cd tools/mcp-server && npm install
   ```

2. **Create or update `.mcp.json`** in the project root:
   ```json
   {
     "mcpServers": {
       "project-tools": {
         "command": "node",
         "args": ["tools/mcp-server/index.js"],
         "cwd": "<absolute-project-path>"
       }
     }
   }
   ```

3. **Test the server** by running it directly and verifying it starts without errors:
   ```bash
   echo '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"test","version":"0.1.0"}}}' | node tools/mcp-server/index.js
   ```

### Phase 5: Document

Add a brief section to `CLAUDE.md` under a `## MCP Tools` heading listing the available tools and what they do. Keep it to a table:

```markdown
## MCP Tools
| Tool | Description |
|------|-------------|
| `tool-name` | What it does |
```

Tell the user:
- "Restart Claude Code (or run `/mcp` to check status) to pick up the new tools"
- List all tools created and what they do
- Suggest how to extend with new tools later

## Important
- **Always ask the user** before building — don't assume which tools are useful
- **Prefer reading over writing** — tools that give Claude information are more valuable than tools that modify things
- **Match the tech stack** — if the project uses TypeScript, write the server in TypeScript
- **Don't duplicate built-in tools** — Claude can already Read, Write, Edit, Grep, Glob, and Bash. Only create tools that provide capabilities BEYOND these basics.

$ARGUMENTS
