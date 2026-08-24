# MCP Server Template

Template structure for creating a custom MCP server for vladks tools.

## Structure

```
mcp-server-template/
├── package.json            # Server metadata and dependencies
├── tsconfig.json           # TypeScript configuration
├── src/
│   ├── index.ts           # Server entry point
│   ├── tools/             # Tool implementations
│   │   ├── tool1.ts       # First tool
│   │   └── tool2.ts       # Second tool
│   └── types.ts           # TypeScript type definitions
├── dist/                  # Compiled output (generated)
└── README.md              # This file
```

## Quick Start

### 1. Initialize Package

```bash
mkdir vladks-mcp-server
cd vladks-mcp-server
npm init -y
```

### 2. Install Dependencies

```bash
npm install @modelcontextprotocol/sdk
npm install --save-dev typescript @types/node
```

### 3. Configure TypeScript

```json
// tsconfig.json
{
  "compilerOptions": {
    "target": "ES2020",
    "module": "commonjs",
    "lib": ["ES2020"],
    "outDir": "./dist",
    "rootDir": "./src",
    "strict": true,
    "esModuleInterop": true,
    "skipLibCheck": true,
    "forceConsistentCasingInFileNames": true
  },
  "include": ["src/**/*"],
  "exclude": ["node_modules", "dist"]
}
```

### 4. Create Server Entry Point

See `src/index.ts` template below.

### 5. Add to Claude Code

```json
// ~/.config/claude-code/settings.json
{
  "mcpServers": {
    "vladks-tools": {
      "command": "node",
      "args": ["/path/to/vladks-mcp-server/dist/index.js"]
    }
  }
}
```

## See Template Files

- `src/index.ts` - Server initialization
- `src/tools/example-tool.ts` - Tool implementation example
- `src/types.ts` - Shared type definitions

## Usage

```bash
# Build
npm run build

# Test (if tests configured)
npm test

# Start server
node dist/index.js
```
