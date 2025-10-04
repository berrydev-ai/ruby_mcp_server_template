# frozen_string_literal: true
require "json"
require_relative "protocol"
require_relative "tools"

module MyMCPServer
  module Core
    class Handlers
      def initialize
        @tools = Tools.new
      end

      def handle(req)
        id     = req["id"]
        method = req["method"]
        params = req["params"] || {}

        case method
        when "initialize"
          return Protocol.ok(id, {
            "protocolVersion" => "2024-11-05",
            "serverInfo" => { "name" => "my_mcp_server", "version" => MyMCPServer::VERSION },
            "capabilities" => { "tools" => { "list" => TrueClass, "call" => TrueClass } }
          }.tap { |h| h["capabilities"]["tools"] = { "list" => true, "call" => true } })

        when "tools/list"
          return Protocol.ok(id, { "tools" => @tools.list })

        when "tools/call"
          tool_name = params.fetch("name")
          args      = params.fetch("arguments", {})
          res = @tools.call(tool_name, args)
          return Protocol.ok(id, { "content" => [{ "type" => "text", "text" => res }] })

        else
          return Protocol.err(id, code: -32601, message: "Method not found: #{method}")
        end
      rescue => e
        return Protocol.err(id, code: -32000, message: e.message, data: e.backtrace&.first)
      end
    end
  end
end
