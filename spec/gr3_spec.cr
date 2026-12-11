require "./spec_helper"
require "../src/gr3"

describe GR3 do
  it "reads an error description from the native library" do
    GR3.geterrorstring(GR3::ERROR_NONE).should eq("GR3_ERROR_NONE")
  end
end
