require "./spec_helper"
require "../src/grm"

describe GRM do
  it "preserves native errors during cleanup and allows a subsequent plot" do
    expect_raises(GRM::Error, /GRM error \(merge\)/) do
      begin
        GRM.with_args do |args|
          GRM.args_push(args, "not_a_plot_key", "i", 1)
          GRM.merge(args)
        end
      ensure
        GRM.finalize
      end
    end
    GRM.plot([1, 2], [1, 3], xlabel: "x", color: "red").should eq(1)
  ensure
    GRM.finalize
  end

  it "stores numeric matrices with dimensions and rejects ragged rows" do
    args = GRM::Args.new
    begin
      args["a"] = [[1, 2, 3], [4, 5, 6]]
      args["b"] = [[1.5], [2.5]]
      %w[a a_dims b b_dims].each { |key| args.contains?(key).should be_true }
      expect_raises(ArgumentError) { args["c"] = [[1], [2, 3]] }
      args.contains?("c").should be_false
    ensure
      args.delete
    end
  end

  it "transfers ownership of nested arguments only once" do
    parent = GRM::Args.new
    child = GRM::Args.new
    begin
      expect_raises(ArgumentError) { parent["bad"] = [child, child] }
      expect_raises(ArgumentError) { parent["bad"] = parent }
      child.deleted?.should be_false
      parent["series"] = [child]
      child.deleted?.should be_true
      expect_raises(ArgumentError) { child.clear }
      expect_raises(ArgumentError) { parent["other"] = child }
    ensure
      child.delete
      parent.delete
    end
  end

  it "allows a plot to be corrected after failed argument validation" do
    plot = GRM::Plot.new.heatmap
    expect_raises(ArgumentError, "z grid data is required") { plot.show }
    plot.data_z([[1, 2, 3], [4, 5, 6]])
    GRM.with_args(plot.build_series_args) do |args|
      cols = rows = 0
      GRM::LibGRM.args_values(args, "z_dims", "ii", pointerof(cols), pointerof(rows)).should eq(1)
      {cols, rows}.should eq({3, 2})
    end
    expect_png { |path| plot.save(path) }
  ensure
    GRM.finalize
  end

  it "passes histogram bin counts and bar colors to GRM" do
    plot = GRM::Plot.new.data([1, 2, 2, 3, 4]).histogram(3).color("red")
    GRM.with_args(plot.build_series_args) do |args|
      bins = color = 0
      GRM::LibGRM.args_values(args, "num_bins", "i", pointerof(bins)).should eq(1)
      GRM::LibGRM.args_values(args, "bar_color", "i", pointerof(color)).should eq(1)
      bins.should eq(3)
      color.should eq(2)
    end
    expect_png { |path| plot.save(path) }
  ensure
    GRM.finalize
  end

  it "can embed the graphics tree in an SVG export" do
    path = File.tempname("grm", ".svg")
    begin
      plot = GRM::Plot.new.data([1, 2, 3], [1, 4, 9]).color("red").xlabel("Distance").ylabel("Time")
      plot.save(path, export_xml: true)
      metadata = GR.getmetadata(path).not_nil!
      metadata.should contain("<root")
      metadata.should contain("Distance")
      metadata.should contain("Time")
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
    figure.title("Updated").xlabel("x").ylabel("y")
    expect_png { |path| figure.save(path) }
    figure.clear
    figure.to_json.should eq("{}")
    figure.to_html.should eq("")
  ensure
    GRM.finalize
  end
end
