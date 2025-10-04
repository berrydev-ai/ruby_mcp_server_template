# frozen_string_literal: true
module MyMCPServer
  module Core
    class Tools
      def list
        [
          {
            "name" => "hello",
            "description" => "Say hello to a name",
            "input_schema" => {
              "type" => "object",
              "properties" => { "name" => { "type" => "string" } },
              "required" => ["name"]
            }
          }
        ]
      end

      def call(name, args)
        case name
        when "hello"
          name = args.fetch("name")
          "Hello, #{name}!"
        else
          raise ArgumentError, "unknown tool: #{name}"
        end
      end
    end
  end
end
