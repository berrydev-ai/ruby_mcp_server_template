# frozen_string_literal: true
module MyMCPServer
  class McpController < ActionController::API
    def create
      dispatcher = MyMCPServer::Core::Dispatcher.new
      body = request.raw_post.presence || "{}"
      json = dispatcher.call(body)
      render json: json, content_type: "application/json"
    end
  end
end
