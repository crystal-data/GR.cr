require "spec"

ENV["GKS_WSTYPE"] = "100" # Render to files without opening a window.

require "../src/gr"

def expect_png(& : String ->)
  path = File.tempname("gr test", ".png")
  begin
    yield path
    File.open(path) do |file|
      file.read_string(8).should eq("\x89PNG\r\n\x1a\n")
    end
  ensure
    File.delete?(path)
  end
end
