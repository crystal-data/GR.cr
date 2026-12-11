require "./libgrm"

module GRM
  # Managed argument container
  class Args
    alias Reference = Args | String | Array(String) | Array(Int32) | Array(Int64) | Array(Float64) | Array(LibC::Char*) | Array(LibGRM::ArgsT) | Array(Args)

    @ptr : LibGRM::ArgsT
    getter? deleted : Bool

    def ptr : LibGRM::ArgsT
      raise ArgumentError.new("Argument container is already consumed or deleted") if @deleted
      @ptr
    end

    # :nodoc:
    def self.push_labels(args, title, xlabel, ylabel, zlabel = nil)
      GRM.args_push(args, "title", "s", title) if title
      GRM.args_push(args, "x_label", "s", xlabel) if xlabel
      GRM.args_push(args, "y_label", "s", ylabel) if ylabel
      GRM.args_push(args, "z_label", "s", zlabel) if zlabel
    end

    # GKS color indices 0 through 7.
    private COLORS      = %w[white black red green blue cyan yellow magenta]
    private COLOR_CODES = %w[w k r g b c y m]

    # :nodoc:
    def self.push_color(args, kind, color)
      name = color.downcase
      index = COLORS.index(name) || COLOR_CODES.index(name)
      raise ArgumentError.new("Unknown GRM color: #{color}") unless index

      key = case kind
            when "scatter", "scatter3" then "marker_color"
            when "barplot", "hist"     then "bar_color"
            when "polar_histogram"     then "face_color"
            else                            "line_color"
            end
      GRM.args_push(args, key, "i", index)
    end

    def initialize
      @ptr = GRM.args_new
      @deleted = false
      @references = [] of Reference
    end

    def initialize(**args)
      initialize
      args.each { |key, value| push(key.to_s, value) }
    end

    def initialize(args : Hash(String, _))
      initialize
      args.each { |key, value| push(key, value) }
    end

    def initialize(args : Hash(Symbol, _))
      initialize
      args.each { |key, value| push(key.to_s, value) }
    end

    def delete
      return if @deleted
      @deleted = true
      GRM.args_delete(@ptr)
      @references.clear
    end

    def finalize
      delete
    end

    def clear
      ERROR_MUTEX.synchronize { LibGRM.args_clear(ptr) }
      @references.clear
    end

    def remove(key : String)
      ERROR_MUTEX.synchronize { LibGRM.args_remove(ptr, key) }
    end

    def contains?(key : String) : Bool
      ERROR_MUTEX.synchronize { LibGRM.args_contains(ptr, key) } == 1
    end

    def []=(key : String, value)
      push(key, value)
    end

    def push(key : String, value : String)
      GRM.args_push(ptr, key, "s", value)
      keep(value)
    end

    def push(key : String, value : Int32)
      GRM.args_push(ptr, key, "i", value)
    end

    def push(key : String, value : Int64)
      GRM.args_push(ptr, key, "i", value.to_i32)
    end

    def push(key : String, value : Float64)
      GRM.args_push(ptr, key, "d", value)
    end

    def push(key : String, value : Args)
      raise ArgumentError.new("Argument container cannot own itself") if same?(value)
      GRM.args_push(ptr, key, "a", value.ptr)
      value.mark_deleted!
      keep(value)
    end

    def push(key : String, values : Array(String))
      raise ArgumentError.new("Array value for key '#{key}' cannot be empty") if values.empty?
      ptrs = values.map { |v| v.to_unsafe.as(LibC::Char*) }
      GRM.args_push(ptr, key, "nS", ptrs.size, ptrs.to_unsafe)
      keep(values)
      keep(ptrs)
    end

    def push(key : String, values : Array(Int32) | Array(Int64))
      raise ArgumentError.new("Array value for key '#{key}' cannot be empty") if values.empty?
      data = values.is_a?(Array(Int32)) ? values.dup : values.map(&.to_i32)
      GRM.args_push(ptr, key, "nI", data.size, data.to_unsafe)
      keep(data)
    end

    def push(key : String, values : Array(Float64))
      raise ArgumentError.new("Array value for key '#{key}' cannot be empty") if values.empty?
      data = values.dup
      GRM.args_push(ptr, key, "nD", data.size, data.to_unsafe)
      keep(data)
    end

    def push(key : String, values : Array(Args))
      raise ArgumentError.new("Array value for key '#{key}' cannot be empty") if values.empty?
      if values.includes?(self) || values.uniq.size != values.size
        raise ArgumentError.new("Nested argument containers must be distinct from each other and their parent")
      end
      ptrs = values.map(&.ptr)
      GRM.args_push(ptr, key, "nA", ptrs.size, ptrs.to_unsafe)
      values.each(&.mark_deleted!)
      keep(values)
      keep(ptrs)
    end

    def push(key : String, values : Array(Array(Int32)) | Array(Array(Float64)))
      raise ArgumentError.new("Array value for key '#{key}' cannot be empty") if values.empty?
      cols = values.first.size
      unless values.all? { |row| row.size == cols }
        raise ArgumentError.new("All rows in 2D array for key '#{key}' must have the same length")
      end
      push(key, values.flatten)
      push("#{key}_dims", [cols, values.size])
    end

    protected def mark_deleted!
      @deleted = true
    end

    private def keep(value : Reference)
      @references << value
    end
  end
end
