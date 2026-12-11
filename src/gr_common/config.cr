# Set gksqt as default because gksterm does not work with homebrew packages.
{% if flag?(:darwin) %}
  ENV["GKSwstype"] ||= "gksqt"
{% end %}

{% if flag?(:win32) %}
  require "c/libloaderapi"

  # Use the fonts shipped with the DLL selected by the Windows loader.
  unless ENV["GRDIR"]?
    flags = LibC::GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT
    if LibC.GetModuleHandleExW(flags, "libGR.dll".to_utf16, out handle) != 0
      buffer = Slice(UInt16).new(32_768)
      length = LibC.GetModuleFileNameW(handle, buffer, buffer.size)
      if 0 < length < buffer.size
        root = Path[String.from_utf16(buffer[0, length])].parent.parent
        ENV["GRDIR"] = root.to_s if Dir.exists?(root / "fonts")
      end
    end
  end
{% end %}

# Set UTF-8 so that non-alphabetic characters can be displayed.
ENV["GKS_ENCODING"] ||= "utf8"
