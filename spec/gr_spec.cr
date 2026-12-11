require "./spec_helper"

describe GR do
  it "preserves UTF-8 text and paths passed to GR" do
    String.new(GR.to_cchar("日本語.png")).should eq("日本語.png")
  end

  it "writes a polyline to a PNG file" do
    expect_png do |path|
      GR.beginprint(path)
      begin
        GR.polyline([0.1, 0.5, 0.9], [0.1, 0.8, 0.3])
      ensure
        GR.endprint
      end
    end
  end

  describe "#version" do
    it "returns the version" do
      v = GR.version
      if v == "Unknown"
        v.should eq "Unknown"
      else
        v.should match(/^\d+\.\d+\.\d+$/)
      end
    end
  end
end
