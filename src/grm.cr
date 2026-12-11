require "./gr_common/config.cr"
require "./gr_common/exceptions"
require "./grm/libgrm"
require "./grm/args"
require "./grm/plot"
require "./grm/figure"

module GRM
  extend self

  ERROR_MUTEX = Mutex.new

  class Error < GRCommon::GRError
  end

  def check_error!(context : String? = nil)
    code = LibGRM.get_error_code.to_i32
    return if code == 0

    enum_value = LibGRM::ErrorT.from_value?(code)
    code_name = enum_value ? enum_value.to_s : code.to_s
    prefix = context ? "GRM error (#{context})" : "GRM error"
    raise Error.new("#{prefix}: #{code_name}")
  end

  def with_error_check(context : String? = nil, &)
    ERROR_MUTEX.synchronize do
      result = yield
      check_error!(context)
      result
    end
  end

  # Argument operations report errors directly. The global error code belongs
  # to the last plot operation and may still be set during cleanup.
  def args_new
    args = ERROR_MUTEX.synchronize { LibGRM.args_new }
    raise Error.new("Could not allocate GRM arguments") if args.null?
    args
  end

  def args_push(*args)
    result = ERROR_MUTEX.synchronize { LibGRM.args_push(*args) }
    raise Error.new("Could not push GRM argument") if result == 0
    result
  end

  def args_delete(args)
    ERROR_MUTEX.synchronize { LibGRM.args_delete(args) }
  end

  def clear
    with_error_check("clear") { LibGRM.clear }
  end

  def render
    with_error_check("render") { LibGRM.render }
  end

  def finalize
    ERROR_MUTEX.synchronize { LibGRM.finalize }
  end

  def export(path, export_xml : Bool)
    export(path, export_xml ? 1 : 0)
  end

  def export(path, export_xml = 0)
    with_error_check("export") { LibGRM.export(path, export_xml) }
  end

  def dump_html(plot_id)
    with_error_check("dump_html") do
      plot_id ? LibGRM.dump_html(plot_id) : LibGRM.dump_html(nil)
    end
  end

  def dump_json_str
    with_error_check("dump_json_str") { LibGRM.dump_json_str }
  end

  def switch(*args)
    with_error_check("switch") { LibGRM.switch(*args) }
  end

  def max_plot_id
    with_error_check("max_plot_id") { LibGRM.max_plot_id }
  end

  # Takes ownership of the arguments and releases them even if the block raises.
  def self.with_args(args : LibGRM::ArgsT = args_new, & : LibGRM::ArgsT -> Void)
    begin
      yield(args)
    ensure
      args_delete(args)
    end
  end

  def merge(args : Args)
    merge(args.ptr)
  end

  def merge(args : LibGRM::ArgsT)
    with_error_check("merge") { LibGRM.merge(args) }
  end

  def merge_hold(args : Args)
    with_error_check("merge_hold") { LibGRM.merge_hold(args.ptr) }
  end

  def merge_named(args : Args, identificator : String)
    with_error_check("merge_named") { LibGRM.merge_named(args.ptr, identificator) }
  end

  def merge_extended(args : Args, hold : Int32 = 0)
    with_error_check("merge_extended") { LibGRM.merge_extended(args.ptr, hold, Pointer(LibC::Char).null) }
  end

  def merge_extended(args : Args, hold : Int32, identificator : String)
    with_error_check("merge_extended") { LibGRM.merge_extended(args.ptr, hold, identificator) }
  end

  # Low-level plot entrypoints
  def plot(args : Args)
    plot(args.ptr)
  end

  def plot(args : LibGRM::ArgsT)
    with_error_check("plot") { LibGRM.plot(args) }
  end

  # High-level convenience helpers (Plot-based)
  def plot(x : Array(Number), y : Array(Number), z : Array(Number)? = nil,
           kind : String = "line", title : String? = nil,
           xlabel : String? = nil, ylabel : String? = nil, zlabel : String? = nil,
           color : String? = nil)
    if x.size != y.size
      raise GRCommon::DimensionMismatchError.new(
        "X and Y arrays must have equal length: x=#{x.size}, y=#{y.size}"
      )
    end

    if z && z.size != x.size
      raise GRCommon::DimensionMismatchError.new(
        "X and Z arrays must have equal length: x=#{x.size}, z=#{z.size}"
      )
    end

    if x.empty? || y.empty?
      raise GRCommon::InvalidDataError.new(
        "X and Y arrays cannot be empty"
      )
    end

    args = Args.new
    begin
      args.push("x", x.map(&.to_f64))
      args.push("y", y.map(&.to_f64))
      args.push("z", z.map(&.to_f64)) if z
      args.push("kind", kind)
      Args.push_labels(args.ptr, title, xlabel, ylabel, zlabel)
      Args.push_color(args.ptr, kind, color) if color
      plot(args)
    ensure
      args.delete
    end
  end

  private def show_plot(plot, title, *, xlabel = nil, ylabel = nil, zlabel = nil, color = nil)
    plot.title(title) if title
    plot.xlabel(xlabel) if xlabel
    plot.ylabel(ylabel) if ylabel
    plot.zlabel(zlabel) if zlabel
    plot.color(color) if color
    plot.show
  end

  def scatter(x : Array(Number), y : Array(Number),
              title : String? = nil,
              xlabel : String? = nil,
              ylabel : String? = nil,
              color : String? = nil)
    show_plot(Plot.new.data(x, y).scatter, title, xlabel: xlabel, ylabel: ylabel, color: color)
  end

  def barplot(x : Array(Number), y : Array(Number),
              title : String? = nil,
              xlabel : String? = nil,
              ylabel : String? = nil,
              color : String? = nil)
    show_plot(Plot.new.data(x, y).barplot, title, xlabel: xlabel, ylabel: ylabel, color: color)
  end

  def stairs(x : Array(Number), y : Array(Number),
             title : String? = nil,
             xlabel : String? = nil,
             ylabel : String? = nil,
             color : String? = nil)
    show_plot(Plot.new.data(x, y).stairs, title, xlabel: xlabel, ylabel: ylabel, color: color)
  end

  def stem(x : Array(Number), y : Array(Number),
           title : String? = nil,
           xlabel : String? = nil,
           ylabel : String? = nil,
           color : String? = nil)
    show_plot(Plot.new.data(x, y).stem, title, xlabel: xlabel, ylabel: ylabel, color: color)
  end

  def hexbin(x : Array(Number), y : Array(Number),
             title : String? = nil,
             xlabel : String? = nil,
             ylabel : String? = nil,
             color : String? = nil)
    show_plot(Plot.new.data(x, y).hexbin, title, xlabel: xlabel, ylabel: ylabel, color: color)
  end

  def histogram(data : Array(Number),
                bins : Int32 = 50,
                title : String? = nil,
                xlabel : String? = nil,
                ylabel : String? = nil,
                color : String? = nil)
    show_plot(Plot.new.data(data).histogram(bins), title, xlabel: xlabel, ylabel: ylabel, color: color)
  end

  def plot3(x : Array(Number), y : Array(Number), z : Array(Number),
            title : String? = nil,
            xlabel : String? = nil,
            ylabel : String? = nil,
            zlabel : String? = nil,
            color : String? = nil)
    show_plot(Plot.new.data(x, y, z).plot3, title, xlabel: xlabel, ylabel: ylabel, zlabel: zlabel, color: color)
  end

  def scatter3(x : Array(Number), y : Array(Number), z : Array(Number),
               title : String? = nil,
               xlabel : String? = nil,
               ylabel : String? = nil,
               zlabel : String? = nil,
               color : String? = nil)
    show_plot(Plot.new.data(x, y, z).scatter3, title, xlabel: xlabel, ylabel: ylabel, zlabel: zlabel, color: color)
  end

  def surface(x : Array(Number), y : Array(Number), z : Array(Array(Number)),
              title : String? = nil,
              xlabel : String? = nil,
              ylabel : String? = nil,
              zlabel : String? = nil)
    show_plot(Plot.new.data2d(x, y, z).surface, title, xlabel: xlabel, ylabel: ylabel, zlabel: zlabel)
  end

  def contourf(x : Array(Number), y : Array(Number), z : Array(Array(Number)),
               title : String? = nil,
               xlabel : String? = nil,
               ylabel : String? = nil)
    show_plot(Plot.new.data2d(x, y, z).contourf, title, xlabel: xlabel, ylabel: ylabel)
  end

  def contour(x : Array(Number), y : Array(Number), z : Array(Array(Number)),
              title : String? = nil,
              xlabel : String? = nil,
              ylabel : String? = nil)
    show_plot(Plot.new.data2d(x, y, z).contour, title, xlabel: xlabel, ylabel: ylabel)
  end

  def polarhistogram(theta : Array(Number),
                     title : String? = nil,
                     color : String? = nil)
    show_plot(Plot.new.data(theta).polarhistogram, title, color: color)
  end

  def polar(theta : Array(Number), r : Array(Number),
            title : String? = nil,
            color : String? = nil)
    show_plot(Plot.new.data(theta, r).polar, title, color: color)
  end

  def heatmap(x : Array(Number), y : Array(Number), z : Array(Array(Number)),
              title : String? = nil,
              xlabel : String? = nil,
              ylabel : String? = nil)
    show_plot(Plot.new.data2d(x, y, z).heatmap, title, xlabel: xlabel, ylabel: ylabel)
  end

  def imshow(z : Array(Array(Number)),
             title : String? = nil)
    show_plot(Plot.new.data_image(z).imshow, title)
  end

  def isosurface(c : Array(Array(Array(Number))),
                 isovalue : Number? = nil,
                 title : String? = nil)
    plot = Plot.new.data_volume(c).isosurface
    plot.isovalue(isovalue) if isovalue
    show_plot(plot, title)
  end

  def shade(x : Array(Number), y : Array(Number), z : Array(Array(Number)),
            title : String? = nil,
            xlabel : String? = nil,
            ylabel : String? = nil)
    show_plot(Plot.new.data2d(x, y, z).shade, title, xlabel: xlabel, ylabel: ylabel)
  end

  def volume(c : Array(Array(Array(Number))),
             algorithm : String? = nil,
             title : String? = nil)
    plot = Plot.new.data_volume(c).volume
    plot.algorithm(algorithm) if algorithm
    show_plot(plot, title)
  end
end
