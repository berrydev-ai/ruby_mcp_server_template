# frozen_string_literal: true
require "rails/engine"
require_relative "core/dispatcher"

module MyMCPServer
  class Engine < ::Rails::Engine
    isolate_namespace MyMCPServer
  end
end
