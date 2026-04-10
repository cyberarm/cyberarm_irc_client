begin
  require_relative "../cyberarm_engine/lib/cyberarm_engine"
rescue LoadError
  require "cyberarm_engine"
end
require "faker"

require_relative "lib/window"

window = CyberarmIRCClient::Window.new(width: 1280, height: 800, resizable: true)
window.show
