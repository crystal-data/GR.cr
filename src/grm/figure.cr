require "./plot"

module GRM
  class Figure
    @@next_plot_id = 1

    getter plot_id : Int32

    @plots = [] of Plot
    @title : String?
    @xlabel : String?
    @ylabel : String?
    @created = false
    @dirty = true

    def initialize
      @plot_id = @@next_plot_id
      @@next_plot_id += 1
    end

    def initialize(@plot_id : Int32)
    end

    def add_plot(& : Plot -> Plot)
      add_plot(yield Plot.new)
    end

    def add_plot(plot : Plot)
      @plots << plot
      @dirty = true
      self
    end

    def show
      return self if @plots.empty? || !@dirty

      clear_plot if @created
      @plots.each_with_index do |plot, index|
        GRM.with_args(plot.build_series_args) do |args|
          GRM.args_push(args, "plot_id", "i", @plot_id)
          # Figure labels belong to the last series only.
          Args.push_labels(args, @title, @xlabel, @ylabel) if index == @plots.size - 1
          GRM.merge(args)
        end
      end

      @created = true
      @dirty = false
      self
    end

    def save(path : String, *, export_xml : Bool = false)
      return self if @plots.empty?

      select_plot
      GRM.export(path, export_xml)
      self
    end

    def title(text : String)
      @title = text
      @dirty = true
      self
    end

    def xlabel(text : String)
      @xlabel = text
      @dirty = true
      self
    end

    def ylabel(text : String)
      @ylabel = text
      @dirty = true
      self
    end

    def to_html(id : String? = nil) : String
      return "" if @plots.empty?

      select_plot
      String.new(GRM.dump_html(id))
    end

    def to_json : String
      return "{}" if @plots.empty?

      select_plot
      String.new(GRM.dump_json_str)
    end

    def clear
      clear_plot if @created
      @plots.clear
      @created = false
      @dirty = true
      self
    end

    private def select_plot
      show
      GRM.switch(@plot_id)
    end

    private def clear_plot
      GRM.switch(@plot_id)
      GRM.clear
    end
  end
end
