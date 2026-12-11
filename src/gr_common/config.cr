# Set gksqt as default because gksterm does not work with homebrew packages.
{% if flag?(:darwin) %}
  ENV["GKSwstype"] ||= "gksqt"
{% end %}

{% if flag?(:win32) %}
  # GKS needs GRDIR to find the fonts shipped alongside the Windows DLLs.
  unless ENV["GRDIR"]?
    if dll = Process.find_executable("libGR.dll")
      root = Path[dll].parent.parent
      ENV["GRDIR"] = root.to_s if Dir.exists?(root / "fonts")
    end
  end
{% end %}

# Set UTF-8 so that non-alphabetic characters can be displayed.
ENV["GKS_ENCODING"] ||= "utf8"
