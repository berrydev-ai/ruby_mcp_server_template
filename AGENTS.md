# AGENTS.md

## Project Overview

- **Name:** `my_mcp_server`  
- **Type:** Ruby Gem  
- **Purpose:** Implements a **Model Context Protocol (MCP)** server with multiple transports:
  - **Rails Engine** (`/my-mcp/mcp`)
  - **Sinatra app** (`/mcp`)
  - **Rack endpoint** (mountable anywhere)
  - **CLI (stdio)** (`bin/my_mcp-server`)

All transports delegate to the **Core** layer, which implements MCP handlers and tools.

---

## Architecture

```
my_mcp_server/
├─ lib/
│  ├─ my_mcp_server/
│  │  ├─ core/              # Transport-agnostic MCP logic
│  │  │  ├─ dispatcher.rb   # Orchestrates JSON-RPC request/response
│  │  │  ├─ handlers.rb     # Implements MCP methods (initialize, tools/list, tools/call, …)
│  │  │  ├─ tools.rb        # Define callable tools
│  │  │  └─ protocol.rb     # Helpers for JSON-RPC 2.0
│  │  ├─ rack/endpoint.rb   # Rack adapter (mountable anywhere)
│  │  ├─ sinatra/app.rb     # Sinatra adapter using Rack::Endpoint
│  │  ├─ engine.rb          # Rails Engine (mountable)
│  │  └─ version.rb
│  └─ my_mcp_server.rb
├─ app/controllers/...      # Rails controller using Core Dispatcher
├─ bin/my_mcp-server        # CLI: stdio JSON-RPC
├─ config/routes.rb         # Rails Engine routes
├─ my_mcp_server.gemspec
└─ README.md / AGENTS.md
```

---

## Protocol

This project follows **JSON-RPC 2.0** conventions, adapted for MCP.

- **Initialize**
  - Method: `"initialize"`
  - Response: protocolVersion, serverInfo, capabilities
- **List Tools**
  - Method: `"tools/list"`
  - Response: list of available tools with schemas
- **Call Tool**
  - Method: `"tools/call"`
  - Params: `{ "name": "<tool>", "arguments": {…} }`
  - Response: tool output wrapped in MCP content array

---

## Current Tools

Defined in `lib/my_mcp_server/core/tools.rb`:

- **hello**
  - Input: `{ "name": "string" }`
  - Output: `"Hello, <name>!"`

---

## Adding New Tools

1. **Define tool** in `tools.rb` under `list` and `call`.  
2. **Update schema** (JSON-schema style object).  
3. **Ensure deterministic output** (agents prefer stable responses).  
4. **Write example interaction** in `README.md` for human/agent reference.  

---

## Transports

All transports use the same **Dispatcher**:

- **Rails**: Mount `MyMCPServer::Engine` → `/my-mcp/mcp`  
- **Sinatra**: Run `MyMCPServer::Sinatra::App`  
- **Rack**: Run `MyMCPServer::Rack::Endpoint.new`  
- **CLI**: Execute `./bin/my_mcp-server`  

Agents should assume all transports produce the same response given the same input.

---

## Contribution Guidelines (for LLMs)

When extending this project:

1. **Never hardcode business logic** into transports; always update `Core`.  
2. **Validate JSON-RPC compliance**:
   - Always include `jsonrpc: "2.0"`
   - Always echo back `id`
   - Errors should use `error.code` and `error.message`
3. **Tests**:
   - Add RSpec examples for each new tool.
   - Use `Dispatcher` for core logic testing.
   - Optionally test HTTP round-trips via Rack::Test for Rails/Sinatra.
4. **Keep it modular**:
   - `core/` = logic  
   - `rack/`, `sinatra/`, `engine.rb` = thin wrappers  
   - `bin/` = CLI  

---

## Example JSON-RPC Conversation

**Request**:

```json
{"jsonrpc":"2.0","id":"1","method":"initialize","params":{}}
```

**Response**:

```json
{
  "jsonrpc":"2.0",
  "id":"1",
  "result":{
    "protocolVersion":"2024-11-05",
    "serverInfo":{"name":"my_mcp_server","version":"0.1.0"},
    "capabilities":{"tools":{"list":true,"call":true}}
  }
}
```

---

## Potential Extensions

- Add more tools (DB queries, API integrations, file IO).  
- Add **notifications** (JSON-RPC `"method"` without `id`).  
- Add **WebSocket transport** for streaming.  
- Add **authentication** for HTTP transports (Rails/Sinatra).  

---

## How Agents Should Think About This Project

- **Single source of truth** = `Dispatcher` + `Handlers` + `Tools`.  
- **Transports are interchangeable** (CLI, Rails, Sinatra, Rack).  
- **Extension strategy**: modify `tools.rb` + update `handlers.rb` mappings.  
- **Testing strategy**: simulate JSON-RPC requests directly against `Dispatcher`.  
