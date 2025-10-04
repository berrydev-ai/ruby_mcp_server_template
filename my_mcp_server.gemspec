# frozen_string_literal: true

Gem::Specification.new do |spec|
  spec.name          = "my_mcp_server"
  spec.version       = "0.1.0"
  spec.authors       = ["You"]
  spec.email         = ["you@example.com"]
  spec.summary       = "Minimal MCP server with a Rails Engine + stdio CLI"
  spec.description   = "A tiny, example MCP server packaged as a gem, with a mountable Rails Engine and a stdio CLI."
  spec.homepage      = "https://example.com/my_mcp_server"
  spec.license       = "MIT"

  spec.files = Dir["{app,bin,config,lib}/**/*", "README.md", "LICENSE.txt"]
  spec.bindir = "bin"
  spec.executables = ["my_mcp-server"]
  spec.require_paths = ["lib"]

  spec.add_dependency "json", ">= 2.6"
  spec.add_dependency "activesupport", ">= 7.0"
  spec.add_dependency "railties", ">= 7.0"
  spec.add_dependency "actionpack", ">= 7.0"
  spec.add_dependency "rack", ">= 2.2"
  spec.add_dependency "sinatra", ">= 3.0"

  spec.metadata = {
    "source_code_uri" => "https://example.com/my_mcp_server",
    "rubygems_mfa_required" => "true"
  }
end
