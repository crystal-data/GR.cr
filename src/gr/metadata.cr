require "./libgr"

{% if flag?(:win32) %}
  require "c/libloaderapi"
{% end %}

module GR
  def setmetadata(metadata : String)
    LibGR.setmetadata(metadata.check_no_null_byte)
  end

  # Read embedded SVG or PDF metadata, returning nil if unavailable.
  def getmetadata(path : Path | String) : String?
    # In 0.73.29 gr_getmetadata closes the FILE* a second time after the
    # stream reader consumes it. Open the stream ourselves to avoid that.
    stream = Metadata.open(path.to_s.check_no_null_byte)
    return if stream.null?
    getmetadatafromstream(stream)
  end

  # Takes ownership of a C FILE* opened with the same runtime as GKS.
  def getmetadatafromstream(stream : Void*) : String?
    raise ArgumentError.new("null metadata stream") if stream.null?
    data = LibGR.getmetadatafromstream(stream)
    return if data.null?
    begin
      String.new(data)
    ensure
      Metadata.free(data)
    end
  end

  private module Metadata
    {% if flag?(:win32) %}
      # The official MinGW DLLs use MSVCRT even when Crystal uses UCRT.
      # Both the FILE* and the returned allocation must use GKS's runtime.
      CRT = {{ flag?(:msvc) ? "ucrtbase.dll" : "msvcrt.dll" }}

      private def self.symbol(name)
        ok = LibC.GetModuleHandleExW(LibC::GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT, CRT.to_utf16, out handle)
        raise "Cannot locate #{CRT}" if ok == 0
        address = LibC.GetProcAddress(handle, name)
        raise "Cannot locate #{name} in #{CRT}" if address.null?
        address
      end

      def self.open(path)
        open = Proc(UInt16*, UInt16*, Void*).new(symbol("_wfopen"), Pointer(Void).null)
        open.call(path.to_utf16.to_unsafe, "rb".to_utf16.to_unsafe)
      end

      def self.free(data)
        free = Proc(Void*, Nil).new(symbol("free"), Pointer(Void).null)
        free.call(data.as(Void*))
      end
    {% else %}
      lib Stdio
        fun fopen(path : LibC::Char*, mode : LibC::Char*) : Void*
      end

      def self.open(path)
        Stdio.fopen(path, "rb")
      end

      def self.free(data)
        LibC.free(data)
      end
    {% end %}
  end
end
