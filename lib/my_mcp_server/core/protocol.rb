# frozen_string_literal: true
module MyMCPServer
  module Core
    module Protocol
      def self.ok(id, result)
        { jsonrpc: "2.0", id: id, result: result }
      end
      def self.err(id, code:, message:, data: nil)
        { jsonrpc: "2.0", id: id, error: { code: code, message: message, data: data } }
      end
    end
  end
end
