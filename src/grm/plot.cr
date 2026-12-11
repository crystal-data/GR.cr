require "./args"

module GRM
  # Crystal-style Plot class for method chaining
  class Plot
    @title : String?
    @xlabel : String?
    @ylabel : String?
    @zlabel : String?
    @x_data : Array(Float64)?
    @y_data : Array(Float64)?
    @z_data : Array(Float64)?
    @c_data : Array(Float64)?
    @c_dims : Array(Int32)?
    @z_dims : Array(Int32)?
    @nbins : Int32?
    @isovalue : Float64?
    @algorithm : String?

    getter kind : String?
    getter color : String?

    # The caller owns the returned arguments.
    def build_series_args : LibGRM::ArgsT
      args = GRM.args_new

      kind = @kind || "line"
      GRM.args_push(args, "kind", "s", kind)

      case kind
      when "line", "scatter", "barplot", "stairs", "stem", "hexbin", "polar"
        push_xy(args)
      when "plot3", "scatter3"
        push_xyz(args)
      when "hist", "polar_histogram"
        push_x(args)
      when "surface", "contour", "contourf"
        push_z_grid(args, include_dims: false)
      when "heatmap", "shade"
        push_z_grid(args, include_dims: true)
      when "imshow"
        push_c_grid(args, 2)
      when "isosurface"
        push_c_grid(args, 3)
        if isovalue = @isovalue
          GRM.args_push(args, "isovalue", "d", isovalue)
        end
      when "volume"
        push_c_grid(args, 3)
        if algorithm = @algorithm
          GRM.args_push(args, "algorithm", "s", algorithm)
        end
      else
        raise ArgumentError.new("unsupported kind: #{kind}")
      end

      if color = @color
        Args.push_color(args, kind, color)
      end
      if nbins = @nbins
        GRM.args_push(args, "num_bins", "i", nbins)
      end

      args
    rescue ex
      GRM.args_delete(args) if args
      raise ex
    end

    private def with_plot_args(&)
      GRM.with_args(build_series_args) do |args|
        Args.push_labels(args, @title, @xlabel, @ylabel, @zlabel)
        yield args
      end
    end

    # Data setting methods (chainable)
    def data(x : Array(Number))
      @x_data = x.map(&.to_f64)
      self
    end

    def data(x : Array(Number), y : Array(Number))
      raise ArgumentError.new("x and y arrays must have the same size") if x.size != y.size
      @x_data = x.map(&.to_f64)
      @y_data = y.map(&.to_f64)
      self
    end

    def data(x : Array(Number), y : Array(Number), z : Array(Number))
      raise ArgumentError.new("x, y, and z arrays must have the same size") if x.size != y.size || x.size != z.size
      @x_data = x.map(&.to_f64)
      @y_data = y.map(&.to_f64)
      @z_data = z.map(&.to_f64)
      self
    end

    private def grid_size(grid, name)
      raise ArgumentError.new("#{name} must be non-empty") if grid.empty?
      cols = grid.first.size
      unless grid.all? { |row| row.size == cols }
        raise ArgumentError.new("all rows of #{name} must have the same length")
      end
      {grid.size, cols}
    end

    # 2D data helper for surface/contourf/heatmap/shade (z: rows x cols)
    def data2d(x : Array(Number), y : Array(Number), z : Array(Array(Number)))
      rows, cols = grid_size(z, "z")
      raise ArgumentError.new("x length must equal columns (#{x.size} != #{cols})") unless x.size == cols
      raise ArgumentError.new("y length must equal rows (#{y.size} != #{rows})") unless y.size == rows

      @x_data = x.map(&.to_f64)
      @y_data = y.map(&.to_f64)
      set_z_grid(z, rows, cols)
    end

    def data_z(z : Array(Array(Number)))
      set_z_grid(z, *grid_size(z, "z"))
    end

    private def set_z_grid(z, rows, cols)
      @z_data = z.flatten.map(&.to_f64)
      @z_dims = [cols, rows]
      self
    end

    def data_image(c : Array(Array(Number)))
      rows, cols = grid_size(c, "c")

      @c_data = c.flatten.map(&.to_f64)
      @c_dims = [cols, rows]
      self
    end

    def data_volume(c : Array(Array(Array(Number))))
      raise ArgumentError.new("c must be non-empty") if c.empty?
      dim_x = c.size
      dim_y = c.first.size
      dim_z = c.first.first.size
      raise ArgumentError.new("all rows must have the same length") unless c.all? { |row| row.size == dim_y }
      raise ArgumentError.new("all columns must have the same length") unless c.all? { |row| row.all? { |col| col.size == dim_z } }

      flattened = Array(Float64).new(dim_x * dim_y * dim_z)
      c.each do |plane|
        plane.each do |row|
          row.each do |value|
            flattened << value.to_f64
          end
        end
      end

      @c_data = flattened
      @c_dims = [dim_x, dim_y, dim_z]
      self
    end

    # Plot type methods (chainable)
    def scatter
      @kind = "scatter"
      self
    end

    def barplot
      @kind = "barplot"
      self
    end

    def stairs
      @kind = "stairs"
      self
    end

    def stem
      @kind = "stem"
      self
    end

    def hexbin
      @kind = "hexbin"
      self
    end

    def histogram(bins : Int32 = 50)
      @kind = "hist"
      @nbins = bins
      self
    end

    def plot3
      @kind = "plot3"
      self
    end

    def scatter3
      @kind = "scatter3"
      self
    end

    # Grid dimensions come from the data. Keep the optional m and n parameters for callers.
    def surface(m : Int32? = nil, n : Int32? = nil)
      @kind = "surface"
      self
    end

    def contourf(m : Int32? = nil, n : Int32? = nil)
      @kind = "contourf"
      self
    end

    def contour(m : Int32? = nil, n : Int32? = nil)
      @kind = "contour"
      self
    end

    def heatmap(m : Int32? = nil, n : Int32? = nil)
      @kind = "heatmap"
      self
    end

    def imshow
      @kind = "imshow"
      self
    end

    def isosurface
      @kind = "isosurface"
      self
    end

    def polarhistogram
      @kind = "polar_histogram"
      self
    end

    def polar
      @kind = "polar"
      self
    end

    def shade(m : Int32? = nil, n : Int32? = nil)
      @kind = "shade"
      self
    end

    def volume
      @kind = "volume"
      self
    end

    def isovalue(value : Number)
      @isovalue = value.to_f64
      self
    end

    def algorithm(value : String)
      @algorithm = value
      self
    end

    # Label methods (chainable)
    def title(text : String)
      @title = text
      self
    end

    def xlabel(text : String)
      @xlabel = text
      self
    end

    def ylabel(text : String)
      @ylabel = text
      self
    end

    def zlabel(text : String)
      @zlabel = text
      self
    end

    def color(color : String)
      @color = color
      self
    end

    def show
      with_plot_args do |args|
        GRM.clear
        GRM.plot(args)
      end
      self
    end

    def render
      GRM.render
      self
    end

    def save(path : String, *, export_xml : Bool = false)
      with_plot_args do |args|
        GRM.plot(args)
        GRM.export(path, export_xml)
      end
      self
    end

    def to_html(plot_id : String? = nil) : String
      show
      String.new(GRM.dump_html(plot_id))
    end

    def to_json : String
      String.new(GRM.dump_json_str)
    end

    private def push_x(args)
      x_data = @x_data
      raise ArgumentError.new("x data is required") unless x_data
      GRM.args_push(args, "x", "nD", x_data.size, x_data)
    end

    private def push_xy(args)
      x_data = @x_data
      y_data = @y_data
      raise ArgumentError.new("x and y data are required") unless x_data && y_data
      GRM.args_push(args, "x", "nD", x_data.size, x_data)
      GRM.args_push(args, "y", "nD", y_data.size, y_data)
    end

    private def push_xyz(args)
      x_data = @x_data
      y_data = @y_data
      z_data = @z_data
      raise ArgumentError.new("x, y, and z data are required") unless x_data && y_data && z_data
      GRM.args_push(args, "x", "nD", x_data.size, x_data)
      GRM.args_push(args, "y", "nD", y_data.size, y_data)
      GRM.args_push(args, "z", "nD", z_data.size, z_data)
    end

    private def push_z_grid(args, include_dims : Bool)
      z_data = @z_data
      z_dims = @z_dims
      raise ArgumentError.new("z grid data is required") unless z_data && z_dims
      GRM.args_push(args, "z", "nD", z_data.size, z_data)
      if include_dims
        GRM.args_push(args, "z_dims", "ii", z_dims[0], z_dims[1])
      end
      if x_data = @x_data
        GRM.args_push(args, "x", "nD", x_data.size, x_data)
      end
      if y_data = @y_data
        GRM.args_push(args, "y", "nD", y_data.size, y_data)
      end
    end

    private def push_c_grid(args, dims : Int32)
      c_data = @c_data
      c_dims = @c_dims
      raise ArgumentError.new("c grid data is required") unless c_data && c_dims
      raise ArgumentError.new("c_dims must have length #{dims}") unless c_dims.size == dims
      GRM.args_push(args, "c", "nD", c_data.size, c_data)
      if dims == 2
        GRM.args_push(args, "c_dims", "ii", c_dims[0], c_dims[1])
      else
        GRM.args_push(args, "c_dims", "nI", 3, c_dims)
      end
    end
  end
end
