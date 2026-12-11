# Set gksqt as default because gksterm does not work with homebrew packages.
{% if flag?(:darwin) %}
  ENV["GKSwstype"] ||= "gksqt"
{% end %}

{% if flag?(:win32) %}
  require "c/libloaderapi"

  # :nodoc:
  module GRCommon::Windows
    def self.module_handle(name : String)
      flags = LibC::GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT
      return if LibC.GetModuleHandleExW(flags, name.to_utf16, out handle) == 0
      handle
    end

    # Use the fonts shipped with the DLL selected by the Windows loader.
    def self.gr_directory : Path?
      handle = module_handle("libGR.dll") || return
      buffer = Slice(UInt16).new(32_768)
      length = LibC.GetModuleFileNameW(handle, buffer, buffer.size)
      return unless 0 < length < buffer.size

      root = Path[String.from_utf16(buffer[0, length])].parent.parent
      root if Dir.exists?(root / "fonts")
    end
  end

  ENV["GRDIR"] ||= GRCommon::Windows.gr_directory.try(&.to_s)
{% end %}

# Set UTF-8 so that non-alphabetic characters can be displayed.
ENV["GKS_ENCODING"] ||= "utf8"
