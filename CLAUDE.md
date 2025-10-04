# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is an example MCP (Model Context Protocol) server packaged as a Ruby gem that provides JSON-RPC 2.0 endpoints. The server can run in three transport modes:
- **Rails Engine** - Mountable at `/my-mcp` in Rails apps
- **Sinatra App** - Standalone Sinatra server
- **CLI stdio** - Process-based communication via stdin/stdout

## Architecture

The codebase follows a **transport-agnostic core** pattern:

```
lib/my_mcp_server/core/
  ├── dispatcher.rb    # Parses JSON-RPC requests, calls handlers
  ├── handlers.rb      # Routes methods (initialize, tools/list, tools/call)
  ├── tools.rb         # Tool definitions and implementations
  └── protocol.rb      # JSON-RPC 2.0 response formatting
```

**Transports** (all delegate to `Core::Dispatcher`):
- `app/controllers/my_mcp_server/mcp_controller.rb` - Rails controller
- `lib/my_mcp_server/sinatra/app.rb` - Sinatra app (POST `/mcp`)
- `lib/my_mcp_server/rack/endpoint.rb` - Rack middleware
- `bin/my_mcp-server` - stdio CLI

## Common Commands

### Build & Install
```bash
bundle install
rake build            # Builds gem to pkg/
rake install          # Builds and installs locally
```

### Run Sinatra Server
```bash
bundle exec rackup -p 9292
```

### Test with stdio CLI
```bash
./bin/my_mcp-server <<'JSON'
{"jsonrpc":"2.0","id":"1","method":"initialize","params":{}}
{"jsonrpc":"2.0","id":"2","method":"tools/list"}
{"jsonrpc":"2.0","id":"3","method":"tools/call","params":{"name":"hello","arguments":{"name":"World"}}}
JSON
```

### Test HTTP Endpoint
```bash
# Initialize
curl -X POST http://localhost:9292/mcp \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","id":"1","method":"initialize"}'

# List tools
curl -X POST http://localhost:9292/mcp \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","id":"2","method":"tools/list"}'

# Call tool
curl -X POST http://localhost:9292/mcp \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","id":"3","method":"tools/call","params":{"name":"hello","arguments":{"name":"Athena"}}}'
```

## Adding Features

**New tools**: Add to `lib/my_mcp_server/core/tools.rb` in both `#list` (schema) and `#call` (implementation)

**New protocol methods**: Extend `lib/my_mcp_server/core/handlers.rb` case statement

**Transport changes**: Only modify transport layer files (Rails controller, Sinatra app, CLI). Core logic stays transport-agnostic.

## Protocol

- MCP protocol version: `2024-11-05` (set in `handlers.rb:21`)
- Supports: `initialize`, `tools/list`, `tools/call`
- Errors follow JSON-RPC 2.0 spec (code -32601 for method not found, -32000 for internal errors)
