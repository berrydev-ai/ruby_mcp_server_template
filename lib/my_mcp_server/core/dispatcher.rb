# frozen_string_literal: true
require "json"
require_relative "handlers"

module MyMCPServer
  module Core
    class Dispatcher
      def initialize(handlers: Handlers.new)
        @handlers = handlers
      end

      def call(json_str)
        req = JSON.parse(json_str)
        res = @handlers.handle(req)
        JSON.generate(res)
      end
    end
  end
end
