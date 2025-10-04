# frozen_string_literal: true
require "json"
require "rack"
require "my_mcp_server/core/dispatcher"

module MyMCPServer
  module Rack
    class Endpoint
      def initialize
        @dispatcher = MyMCPServer::Core::Dispatcher.new
      end

      def call(env)
        req = ::Rack::Request.new(env)
        return method_not_allowed unless req.post?
        return unsupported_media unless req.media_type == "application/json"

        body = req.body.read
        body = "{}" if body.nil? || body.empty?

        json = @dispatcher.call(body)
        [200, { "Content-Type" => "application/json" }, [json]]
      rescue JSON::ParserError => e
        error(400, "invalid JSON: #{e.message}")
      rescue => e
        error(500, e.message)
      end

      private

      def unsupported_media
        error(415, "Content-Type must be application/json")
      end

      def method_not_allowed
        [405, { "Allow" => "POST", "Content-Type" => "text/plain" }, ["Method Not Allowed"]]
      end

      def error(status, message)
        payload = JSON.generate({ jsonrpc: "2.0", id: nil, error: { code: -32000, message: message } })
        [status, { "Content-Type" => "application/json" }, [payload]]
      end
    end
  end
end
