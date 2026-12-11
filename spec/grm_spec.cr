require "./spec_helper"
require "../src/grm"

describe GRM do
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
