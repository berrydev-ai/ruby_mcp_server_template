# frozen_string_literal: true
require "sinatra/base"
require "my_mcp_server/rack/endpoint"

module MyMCPServer
  module Sinatra
    class App < ::Sinatra::Base
      endpoint = MyMCPServer::Rack::Endpoint.new

      get "/up" do
        content_type "text/plain"
        "ok"
      end

      post "/mcp" do
        status, headers, body = endpoint.call(request.env)
        headers.each { |k, v| response[k] = v }
        halt status, body.each.to_a.join
      end
    end
  end
end
