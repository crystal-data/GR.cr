require "./spec_helper"
require "../src/gr3"

describe GR3 do
  it "reads an error description from the native library" do
    GR3.geterrorstring(GR3::ERROR_NONE).should eq("GR3_ERROR_NONE")
  end

  it "passes the molecule bond color as an RGB pointer" do
    GR3.init
    begin
      positions = [0_f32, 0_f32, 0_f32, 1_f32, 0_f32, 0_f32]
      colors = [1_f32, 0_f32, 0_f32, 0_f32, 0_f32, 1_f32]
      bond_color = StaticArray[0.5_f32, 0.5_f32, 0.5_f32]
      GR3.drawmolecule(2, positions, colors, [0.4_f32, 0.4_f32], 0.1_f32, bond_color, 0.3_f32)
    ensure
      GR3.terminate
    end
  end
end
