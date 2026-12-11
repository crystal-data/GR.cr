require "./spec_helper"
require "../src/grm"

describe GRM do
  it "can embed the graphics tree in an SVG export" do
    path = File.tempname("grm", ".svg")
    begin
      GRM::Plot.new.data([1, 2, 3], [1, 4, 9]).save(path, export_xml: true)
      GR.getmetadata(path).not_nil!.should contain("<root")
    ensure
      File.delete?(path)
      GRM.finalize
    end
  end

  it "exports a plot to PNG" do
    plot = GRM::Plot.new.data([1, 2, 3], [1, 4, 9])
    expect_png { |path| plot.save(path) }
  ensure
    GRM.finalize
  end

  it "exports a figure to PNG" do
    figure = GRM::Figure.new.add_plot { |plot| plot.data([1, 2, 3], [1, 4, 9]) }
    expect_png { |path| figure.save(path) }
  ensure
    GRM.finalize
  end
end
