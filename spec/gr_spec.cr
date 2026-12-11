require "./spec_helper"

describe GR do
  it "round-trips coordinates through the current window and viewport" do
    GR.savestate
    begin
      GR.setwindow(-2.0, 2.0, 0.0, 10.0)
      GR.setviewport(0.1, 0.9, 0.2, 0.8)
      GR.inqwindow.should eq({-2.0, 2.0, 0.0, 10.0})
      GR.inqviewport.should eq({0.1, 0.9, 0.2, 0.8})
      x, y = GR.wctondc(1.0, 5.0)
      x.should be_close(0.7, 1e-10)
      y.should be_close(0.5, 1e-10)
      wx, wy = GR.ndctowc(x, y)
      wx.should be_close(1.0, 1e-10)
      wy.should be_close(5.0, 1e-10)
    ensure
      GR.restorestate
    end
  end

  it "returns the nearest color index and distance, respecting exclusions and the distance limit" do
    index, distance = GR.inqnearestcolorfromrgb(1.0, 0.0, 0.0)
    index.should be >= 0
    distance.should eq(0.0)
    GR.inqnearestcolorfromrgb(1.0, 0.0, 0.0, index, index).first.should_not eq(index)
    index, distance = GR.inqnearestcolorfromrgb(0.181, 0.321, 0.725, distance_max: 1e-6)
    index.should eq(-1)
    distance.should be > 1e-6
  end

  it "round-trips color limits" do
    previous = GR.inqcolorlimits
    begin
      GR.setcolorlimits(-2.5, 7.0)
      GR.inqcolorlimits.should eq({-2.5, 7.0})
    ensure
      GR.setcolorlimits(*previous)
    end
  end

  it "computes and draws axes with native ticks and labels" do
    GR.axis("X", min: 0.0, max: 1.0, tick: 0.25) do |x|
      String.new(x.value.spec).should eq("X")
      x.value.num_ticks.should eq(5)
      x.value.ticks[2].value.should eq(0.5)
      x.value.num_tick_labels.should eq(5)
      x.value.tick_labels[2].tick.should eq(0.5)
      GR.drawaxis(x)
      GR.axis("Y", min: 0.0, max: 1.0, tick: 0.5) do |y|
        GR.drawaxes(x, y, GR::AXES_SIMPLE_AXES | GR::AXES_WITH_GRID)
      end
    end
  end

  it "supports timestamp axes over the current window" do
    previous = GR.inqwindow
    begin
      GR.setwindow(1704067200.0, 1704153600.0, 0.0, 1.0)
      GR.axis("TIMESTAMP") do |axis|
        axis.value.num_tick_labels.should be > 0
        String.new(axis.value.tick_labels[0].label).should_not be_empty
      end
    ensure
      GR.setwindow(*previous)
    end
  end

  it "rejects invalid axis limits and zero tick intervals" do
    expect_raises(ArgumentError) { GR.axis("X", min: 2.0, max: 1.0) { } }
    expect_raises(ArgumentError) { GR.axis("Y", tick: 0.0) { } }
  end

  it "formats numbers with the precision of the tick interval" do
    reference = GR.getformat(0.0, 0.0, 1.0, 0.1, 1)
    reference.decimal_digits.should eq(1)
    GR.ftoa(0.2, reference).should eq("0.2")
    GR.ftoa(1.25).should eq("1.25")
  end

  it "returns volume flags in the order used by GR" do
    _, _, width, height, _ = GR.inqvolumeflags
    begin
      GR.setpicturesizeforvolume(320, 240)
      flags = GR.inqvolumeflags
      {flags[2], flags[3]}.should eq({320, 240})
    ensure
      GR.setpicturesizeforvolume(width, height)
    end
  end

  it "reads SVG and PDF metadata and handles missing files" do
    %w[.svg .pdf].each do |suffix|
      path = File.tempname("gr metadata", suffix)
      begin
        GR.getmetadata(path).should be_nil
        GR.beginprint(path)
        begin
          GR.setmetadata("GR-test 日本語")
          GR.polyline([0.1, 0.9], [0.1, 0.9])
        ensure
          GR.endprint
        end
        GR.getmetadata(path).should eq("GR-test 日本語")
      ensure
        File.delete?(path)
      end
    end
  end

  it "preserves UTF-8 text and paths passed to GR" do
    String.new(GR.to_cchar("日本語.png")).should eq("日本語.png")
  end

  it "measures text using the bundled math font" do
    GR.savestate
    begin
      GR.settextfontprec(GR::DEFAULT_MATH_FONT, 3)
      x, y = GR.inqtext(0.0, 0.0, "π")
      x.max.should be > x.min
      y.max.should be > y.min
    ensure
      GR.restorestate
    end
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
