MyMCPServer::Engine.routes.draw do
  post "/mcp" => "mcp#create"
end
