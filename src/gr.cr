require "./gr_common/config.cr"
require "./gr/constants"
require "./gr/libgr"
require "./gr/metadata"
require "./gr_common/utils"

module GR
  include GRCommon::Utils
  extend self

  def debug
    LibGR.debug
  end

  def initgr
    LibGR.initgr
  end

  def opengks
    LibGR.opengks
  end

  def closegks
    LibGR.closegks
  end

  def updatews
    LibGR.updatews
  end

  def clearws
    LibGR.clearws
  end

  def inqdspsize
    LibGR.inqdspsize(out mwidth, out mheight, out width, out height)
    {mwidth, mheight, width, height}
  end

  def openws(i0, c, i1)
    LibGR.openws(i0, to_cchar(c), i1)
  end

  def closews(i0)
    LibGR.closews(i0)
  end

  def activatews(i0)
    LibGR.activatews(i0)
  end

  def deactivatews(i0)
    LibGR.deactivatews(i0)
  end

  def configurews
    LibGR.configurews
  end

  def polyline(x, y)
    n = ensure_same_length(x, y)
    LibGR.polyline(n, float64(x), float64(y))
  end

  def polymarker(x, y)
    n = ensure_same_length(x, y)
    LibGR.polymarker(n, float64(x), float64(y))
  end

  def fillarea(x, y)
    n = ensure_same_length(x, y)
    LibGR.fillarea(n, float64(x), float64(y))
  end

  def cellarray(xmin, xmax, ymin, ymax, dimx, dimy, color)
    LibGR.cellarray(xmin, xmax, ymin, ymax, dimx, dimy, 1, 1, dimx, dimy, int32_color(color))
  end

  def nonuniformcellarray(x, y, dimx, dimy, color)
    if x.size < dimx || x.size > dimx + 1 || y.size < dimy || y.size > dimy + 1
      raise ArgumentError.new("size mismatch")
    end

    dx = (dimx == x.size ? -dimx : dimx)
    dy = (dimy == y.size ? -dimy : dimy)
    LibGR.nonuniformcellarray(float64(x), float64(y), dx, dy, 1, 1, dimx, dimy, int32_color(color))
  end

  def polarcellarray(x_org, y_org, phimin, phimax, rmin, rmax, dimphi, dimr, color)
    LibGR.polarcellarray(x_org, y_org, phimin, phimax, rmin, rmax, dimphi, dimr, 1, 1, dimphi, dimr, int32_color(color))
  end

  def nonuniformpolarcellarray(phi, r, dimphi, dimr, color)
    if phi.size < dimphi || phi.size > dimphi + 1 || r.size < dimr || r.size > dimr + 1
      raise ArgumentError.new("size mismatch")
    end

    dphi = (dimphi == phi.size ? -dimphi : dimphi)
    dr = (dimr == r.size ? -dimr : dimr)
    LibGR.nonuniformpolarcellarray(0, 0, float64(phi), float64(r), dphi, dr, 1, 1, dimphi, dimr, int32_color(color))
  end

  def text(x, x1, c)
    LibGR.text(x, x1, to_cchar(c))
  end

  def textx(x, y, c, opts)
    LibGR.textx(x, y, to_cchar(c), opts)
  end

  private def text_bounds(size, &)
    tbx = Array.new(size, 0.0)
    tby = Array.new(size, 0.0)
    yield tbx, tby
    {tbx, tby}
  end

  def inqtext(x, y, c)
    text_bounds(4) { |tbx, tby| LibGR.inqtext(x, y, to_cchar(c), tbx, tby) }
  end

  def inqtextx(x, y, c, opts)
    text_bounds(4) { |tbx, tby| LibGR.inqtextx(x, y, to_cchar(c), opts, tbx, tby) }
  end

  def mathtex(x, x1, c)
    LibGR.mathtex(x, x1, to_cchar(c))
  end

  def textext(x, x1, c)
    LibGR.textext(x, x1, to_cchar(c))
  end

  def inqtextext(x, y, c)
    text_bounds(4) { |tbx, tby| LibGR.inqtextext(x, y, to_cchar(c), tbx, tby) }
  end

  def surface(xa, xb, xc, i2)
    expected = xa.size * xb.size
    raise ArgumentError.new("size mismatch") unless xc.size == expected
    LibGR.surface(xa.size, xb.size, float64(xa), float64(xb), float64(xc), i2)
  end

  def contour(xa, xb, xc, xd, i4)
    expected = xa.size * xb.size
    raise ArgumentError.new("size mismatch") unless xd.size == expected
    LibGR.contour(xa.size, xb.size, xc.size, float64(xa), float64(xb),
      float64(xc), float64(xd), i4)
  end

  def contourf(xa, xb, xc, xd, i4)
    expected = xa.size * xb.size
    raise ArgumentError.new("size mismatch") unless xd.size == expected
    LibGR.contourf(xa.size, xb.size, xc.size, float64(xa), float64(xb),
      float64(xc), float64(xd), i4)
  end

  def polyline3d(xa, xb, xc)
    n = ensure_same_length(xa, xb, xc)
    LibGR.polyline3d(n, float64(xa), float64(xb), float64(xc))
  end

  def polymarker3d(xa, xb, xc)
    n = ensure_same_length(xa, xb, xc)
    LibGR.polymarker3d(n, float64(xa), float64(xb), float64(xc))
  end

  def axes3d(x, x1, x2, x3, x4, x5, i, i1, i2, x6)
    LibGR.axes3d(x, x1, x2, x3, x4, x5, i, i1, i2, x6)
  end

  def titles3d(c, c0, c1)
    LibGR.titles3d(to_cchar(c), to_cchar(c0), to_cchar(c1))
  end

  def verrorbars(xa, xb, xc, xd)
    n = ensure_same_length(xa, xb, xc, xd)
    LibGR.verrorbars(n, float64(xa), float64(xb), float64(xc), float64(xd))
  end

  def herrorbars(xa, xb, xc, xd)
    n = ensure_same_length(xa, xb, xc, xd)
    LibGR.herrorbars(n, float64(xa), float64(xb), float64(xc), float64(xd))
  end

  def hexbin(x, y, nbins)
    n = ensure_same_length(x, y)
    LibGR.hexbin(n, float64(x), float64(y), nbins)
  end

  def gdp(x, y, primid, datrec)
    n = ensure_same_length(x, y)
    LibGR.gdp(n, float64(x), float64(y), primid, datrec.size, int32(datrec))
  end

  def spline(x, y, i1, i2)
    n = ensure_same_length(x, y)
    LibGR.spline(n, float64(x), float64(y), i1, i2)
  end

  def gridit(xd, yd, zd, nx, ny)
    n = ensure_same_length(xd, yd, zd)
    x_ptr = Pointer(Float64).malloc(nx)
    y_ptr = Pointer(Float64).malloc(ny)
    z_ptr = Pointer(Float64).malloc(nx * ny)
    LibGR.gridit(n, float64(xd), float64(yd), float64(zd), nx, ny, x_ptr, y_ptr, z_ptr)
    x = Array(Float64).new(nx) { |i| x_ptr[i] }
    y = Array(Float64).new(ny) { |i| y_ptr[i] }
    z = Array(Float64).new(nx * ny) { |i| z_ptr[i] }
    {x, y, z}
  end

  def path(x, y, codes)
    n = ensure_same_length(x, y)
    LibGR.path(n, float64(x), float64(y), to_cchar(codes))
  end

  def setlinetype(type)
    LibGR.setlinetype(type)
  end

  def inqlinetype
    LibGR.inqlinetype(out type)
    type
  end

  def setlinewidth(width)
    LibGR.setlinewidth(width)
  end

  def inqlinewidth
    LibGR.inqlinewidth(out width)
    width
  end

  def setlinecolorind(color)
    LibGR.setlinecolorind(color)
  end

  def inqlinecolorind
    LibGR.inqlinecolorind(out color)
    color
  end

  def setmarkertype(type)
    LibGR.setmarkertype(type)
  end

  def inqmarkertype
    LibGR.inqmarkertype(out type)
    type
  end

  def setmarkersize(size)
    LibGR.setmarkersize(size)
  end

  def inqmarkersize
    LibGR.inqmarkersize(out size)
    size
  end

  def setmarkercolorind(color)
    LibGR.setmarkercolorind(color)
  end

  def inqmarkercolorind
    LibGR.inqmarkercolorind(out color)
    color
  end

  def settextfontprec(font, precision)
    LibGR.settextfontprec(font, precision)
  end

  def setcharexpan(factor)
    LibGR.setcharexpan(factor)
  end

  def setcharspace(spacing)
    LibGR.setcharspace(spacing)
  end

  def settextcolorind(color)
    LibGR.settextcolorind(color)
  end

  def inqtextcolorind
    LibGR.inqtextcolorind(out color)
    color
  end

  def setcharheight(height)
    LibGR.setcharheight(height)
  end

  def setwscharheight(chh, height)
    LibGR.setwscharheight(chh, height)
  end

  def inqcharheight
    LibGR.inqcharheight(out height)
    height
  end

  def setcharup(ux, uy)
    LibGR.setcharup(ux, uy)
  end

  def settextpath(path)
    LibGR.settextpath(path)
  end

  def settextalign(horizontal, vertical)
    LibGR.settextalign(horizontal, vertical)
  end

  def setfillintstyle(style)
    LibGR.setfillintstyle(style)
  end

  def inqfillintstyle
    LibGR.inqfillintstyle(out style)
    style
  end

  def setfillstyle(index)
    LibGR.setfillstyle(index)
  end

  def inqfillstyle
    LibGR.inqfillstyle(out index)
    index
  end

  def setfillcolorind(color)
    LibGR.setfillcolorind(color)
  end

  def inqfillcolorind
    LibGR.inqfillcolorind(out color)
    color
  end

  def setnominalsize(size)
    LibGR.setnominalsize(size)
  end

  def inqnominalsize
    LibGR.inqnominalsize(out size)
    size
  end

  def setcolorrep(index, red, green, blue)
    LibGR.setcolorrep(index, red, green, blue)
  end

  def setwindow(xmin, xmax, ymin, ymax)
    LibGR.setwindow(xmin, xmax, ymin, ymax)
  end

  def inqwindow
    LibGR.inqwindow(out xmin, out xmax, out ymin, out ymax)
    {xmin, xmax, ymin, ymax}
  end

  def setviewport(xmin, xmax, ymin, ymax)
    LibGR.setviewport(xmin, xmax, ymin, ymax)
  end

  def inqviewport
    LibGR.inqviewport(out xmin, out xmax, out ymin, out ymax)
    {xmin, xmax, ymin, ymax}
  end

  def selntran(transform)
    LibGR.selntran(transform)
  end

  def setclip(indicator)
    LibGR.setclip(indicator)
  end

  def setwswindow(xmin, xmax, ymin, ymax)
    LibGR.setwswindow(xmin, xmax, ymin, ymax)
  end

  def setwsviewport(xmin, xmax, ymin, ymax)
    LibGR.setwsviewport(xmin, xmax, ymin, ymax)
  end

  def createseg(segment)
    LibGR.createseg(segment)
  end

  def copysegws(segment)
    LibGR.copysegws(segment)
  end

  def redrawsegws
    LibGR.redrawsegws
  end

  def setsegtran(segment, fx, fy, transx, transy, phi, scalex, scaley)
    LibGR.setsegtran(segment, fx, fy, transx, transy, phi, scalex, scaley)
  end

  def closeseg
    LibGR.closeseg
  end

  def samplelocator
    LibGR.samplelocator(out x, out y, out stat)
    {x, y, stat}
  end

  def emergencyclosegks
    LibGR.emergencyclosegks
  end

  def updategks
    LibGR.updategks
  end

  def setspace(zmin, zmax, rotation, tilt)
    LibGR.setspace(zmin, zmax, rotation, tilt)
  end

  def inqspace
    LibGR.inqspace(out zmin, out zmax, out rotation, out tilt)
    {zmin, zmax, rotation, tilt}
  end

  def setscale(options)
    LibGR.setscale(options)
  end

  def inqscale
    LibGR.inqscale(out options)
    options
  end

  def setscientificformat(format_option)
    LibGR.setscientificformat(format_option)
  end

  def axes(x_tick, y_tick, x_org, y_org, major_x, major_y, tick_size)
    LibGR.axes(x_tick, y_tick, x_org, y_org, major_x, major_y, tick_size)
  end

  # The axis and its native ticks and labels are valid only inside the block.
  def axis(spec : String, *, min = Float64::NAN, max = Float64::NAN, tick = Float64::NAN,
           org = Float64::NAN, position = Float64::NAN, major_count = 1, tick_size = Float64::NAN,
           label_position = Float64::NAN, draw_axis_line : Bool = true, label_orientation = 0, &)
    raise ArgumentError.new("expected X, Y or TIMESTAMP") unless spec.in?("X", "Y", "TIMESTAMP")
    lo, hi, step = min.to_f64, max.to_f64, tick.to_f64
    if lo.nan? || hi.nan?
      xmin, xmax, ymin, ymax = inqwindow
      lo = spec == "Y" ? ymin : xmin if lo.nan?
      hi = spec == "Y" ? ymax : xmax if hi.nan?
    end
    raise ArgumentError.new("invalid axis limits") unless lo.finite? && hi.finite? && lo < hi
    unless step.nan? || (step.finite? && step > 0 && (hi - lo) / step < Int32::MAX - 1)
      raise ArgumentError.new("invalid tick interval")
    end

    axis = LibGR::AxisT.new(min: lo, max: hi, tick: step, org: org.to_f64,
      position: position.to_f64, major_count: major_count, tick_size: tick_size.to_f64,
      label_position: label_position.to_f64, draw_axis_line: draw_axis_line ? 1 : 0,
      label_orientation: label_orientation)
    LibGR.axis(spec, pointerof(axis))
    begin
      yield pointerof(axis)
    ensure
      LibGR.freeaxis(pointerof(axis))
    end
  end

  def drawaxis(axis)
    LibGR.drawaxis(axis)
  end

  def drawaxes(x_axis, y_axis, options = AXES_SIMPLE_AXES)
    LibGR.drawaxes(x_axis, y_axis, options)
  end

  def grid(x_tick, y_tick, x_org, y_org, major_x, major_y)
    LibGR.grid(x_tick, y_tick, x_org, y_org, major_x, major_y)
  end

  def grid3d(x_tick, y_tick, z_tick, x_org, y_org, z_org, major_x, major_y, major_z)
    LibGR.grid3d(x_tick, y_tick, z_tick, x_org, y_org, z_org, major_x, major_y, major_z)
  end

  def settitles3d(x_title, y_title, z_title)
    LibGR.settitles3d(to_cchar(x_title), to_cchar(y_title), to_cchar(z_title))
  end

  def tricontour(x, y, z, levels)
    npoints = ensure_same_length(x, y, z)
    LibGR.tricontour(npoints, float64(x), float64(y), float64(z), levels.size, float64(levels))
  end

  def setcolormap(index)
    LibGR.setcolormap(index)
  end

  def inqcolormap
    LibGR.inqcolormap(out index)
    index
  end

  def setcolormapfromrgb(r, g, b, x = nil)
    n = ensure_same_length(r, g, b)
    x_ptr = x.nil? ? Pointer(Float64).null : float64(x)
    LibGR.setcolormapfromrgb(n, float64(r), float64(g), float64(b), x_ptr)
  end

  def inqcolormapinds
    LibGR.inqcolormapinds(out start_index, out end_index)
    {start_index, end_index}
  end

  def colorbar
    LibGR.colorbar
  end

  def inqcolor(color)
    LibGR.inqcolor(color, out rgb)
    rgb
  end

  def inqcolorfromrgb(red, green, blue)
    LibGR.inqcolorfromrgb(red, green, blue)
  end

  # Returns {index, distance}. An index of -1 means the distance limit was exceeded.
  def inqnearestcolorfromrgb(red, green, blue, excluded_range_min = -1, excluded_range_max = -1, distance_max = Float64::NAN)
    index = LibGR.inqnearestcolorfromrgb(red, green, blue, excluded_range_min, excluded_range_max, distance_max, out distance)
    {index, distance}
  end

  def setcolorlimits(min, max)
    LibGR.setcolorlimits(min, max)
  end

  def inqcolorlimits
    LibGR.inqcolorlimits(out min, out max)
    {min, max}
  end

  def hsvtorgb(h, s, v)
    LibGR.hsvtorgb(h, s, v, out r, out g, out b)
    {r, g, b}
  end

  def tick(amin, amax)
    LibGR.tick(amin, amax)
  end

  def validaterange(amin, amax)
    LibGR.validaterange(amin, amax)
  end

  def adjustlimits(amin, amax)
    new_amin, new_amax = amin.to_f64, amax.to_f64
    LibGR.adjustlimits(pointerof(new_amin), pointerof(new_amax))
    {new_amin, new_amax}
  end

  def adjustrange(amin, amax)
    new_amin, new_amax = amin.to_f64, amax.to_f64
    LibGR.adjustrange(pointerof(new_amin), pointerof(new_amax))
    {new_amin, new_amax}
  end

  def beginprint(pathname)
    LibGR.beginprint(to_cchar(pathname))
  end

  def beginprintext(pathname, mode, fmt, orientation)
    LibGR.beginprintext(to_cchar(pathname), to_cchar(mode), to_cchar(fmt), to_cchar(orientation))
  end

  def endprint
    LibGR.endprint
  end

  def ndctowc(x, y)
    new_x, new_y = x.to_f64, y.to_f64
    LibGR.ndctowc(pointerof(new_x), pointerof(new_y))
    {new_x, new_y}
  end

  def wctondc(x, y)
    new_x, new_y = x.to_f64, y.to_f64
    LibGR.wctondc(pointerof(new_x), pointerof(new_y))
    {new_x, new_y}
  end

  def wc3towc(x, y, z)
    new_x, new_y, new_z = x.to_f64, y.to_f64, z.to_f64
    LibGR.wc3towc(pointerof(new_x), pointerof(new_y), pointerof(new_z))
    {new_x, new_y, new_z}
  end

  def drawrect(xmin, xmax, ymin, ymax)
    LibGR.drawrect(xmin, xmax, ymin, ymax)
  end

  def fillrect(xmin, xmax, ymin, ymax)
    LibGR.fillrect(xmin, xmax, ymin, ymax)
  end

  def drawarc(xmin, xmax, ymin, ymax, a1, a2)
    LibGR.drawarc(xmin, xmax, ymin, ymax, a1, a2)
  end

  def fillarc(xmin, xmax, ymin, ymax, a1, a2)
    LibGR.fillarc(xmin, xmax, ymin, ymax, a1, a2)
  end

  def drawpath(vertices, codes, fill)
    n = vertices.size
    ptr = Pointer(LibGR::VertexT).malloc(n)
    vertices.each_with_index do |(x, y), i|
      ptr[i] = LibGR::VertexT.new(x: x.to_f64, y: y.to_f64)
    end
    LibGR.drawpath(n, ptr, uint8_ptr(codes), fill)
  end

  def setarrowstyle(style)
    LibGR.setarrowstyle(style)
  end

  def setarrowsize(size)
    LibGR.setarrowsize(size)
  end

  def drawarrow(x1, y1, x2, y2)
    LibGR.drawarrow(x1, y1, x2, y2)
  end

  def readimage(path)
    width = Pointer(Int32).malloc
    height = Pointer(Int32).malloc
    data = Pointer(Pointer(Int32)).malloc
    LibGR.readimage(to_cchar(path), width, height, data)
    if width.value > 0 && height.value > 0 && !data.value.null?
      size = width.value * height.value
      pixels = Array(Int32).new(size) { |i| data.value[i] }
      {width.value, height.value, pixels}
    else
      {0, 0, [] of Int32}
    end
  end

  def drawimage(xmin, xmax, ymin, ymax, width, height, data, model = 0)
    LibGR.drawimage(xmin, xmax, ymin, ymax, width, height, int32(data), model)
  end

  def importgraphics(path)
    LibGR.importgraphics(to_cchar(path))
  end

  def setshadow(offsetx, offsety, blur)
    LibGR.setshadow(offsetx, offsety, blur)
  end

  def settransparency(alpha)
    LibGR.settransparency(alpha)
  end

  def inqtransparency
    LibGR.inqtransparency(out alpha)
    alpha
  end

  def setcoordxform(mat)
    LibGR.setcoordxform(float64(mat))
  end

  def begingraphics(path)
    LibGR.begingraphics(to_cchar(path))
  end

  def endgraphics
    LibGR.endgraphics
  end

  def getgraphics
    ptr = LibGR.getgraphics
    ptr.null? ? "" : String.new(ptr)
  end

  def drawgraphics(data)
    LibGR.drawgraphics(to_cchar(data))
  end

  def startlistener
    LibGR.startlistener
  end

  def inqgrplotport
    LibGR.inqgrplotport
  end

  def setgrplotport(port)
    LibGR.setgrplotport(port)
  end

  def inqmathtex(x, y, c)
    text_bounds(4) { |tbx, tby| LibGR.inqmathtex(x, y, to_cchar(c), tbx, tby) }
  end

  def mathtex3d(x, y, z, c, axis)
    LibGR.mathtex3d(x, y, z, to_cchar(c), axis)
  end

  def inqmathtex3d(x, y, z, c, axis)
    tbx = Array.new(4, 0.0)
    tby = Array.new(4, 0.0)
    tbz = Array.new(4, 0.0)
    tby2 = Array.new(4, 0.0)
    LibGR.inqmathtex3d(x, y, z, to_cchar(c), axis, tbx, tby, tbz, tby2)
    {tbx, tby, tbz, tby2}
  end

  def beginselection(index, type)
    LibGR.beginselection(index, type)
  end

  def endselection
    LibGR.endselection
  end

  def moveselection(x, y)
    LibGR.moveselection(x, y)
  end

  def resizeselection(type, x, y)
    LibGR.resizeselection(type, x, y)
  end

  def inqbbox
    LibGR.inqbbox(out xmin, out xmax, out ymin, out ymax)
    {xmin, xmax, ymin, ymax}
  end

  def setbackground(xmin, xmax, ymin, ymax)
    LibGR.setbackground(xmin, xmax, ymin, ymax)
  end

  def clearbackground
    LibGR.clearbackground
  end

  def precision
    LibGR.precision
  end

  def text_maxsize
    LibGR.text_maxsize
  end

  def setregenflags(flags)
    LibGR.setregenflags(flags)
  end

  def inqregenflags
    LibGR.inqregenflags
  end

  def savestate
    LibGR.savestate
  end

  def restorestate
    LibGR.restorestate
  end

  def savecontext(context)
    LibGR.savecontext(context)
  end

  def selectcontext(context)
    LibGR.selectcontext(context)
  end

  def destroycontext(context)
    LibGR.destroycontext(context)
  end

  def unselectcontext
    LibGR.unselectcontext
  end

  def uselinespec(linespec)
    LibGR.uselinespec(to_cchar(linespec))
  end

  def delaunay(x, y)
    n = ensure_same_length(x, y)
    ntri = Pointer(Int32).malloc
    triangles = Pointer(Pointer(Int32)).malloc
    LibGR.delaunay(n, float64(x), float64(y), ntri, triangles)
    if ntri.value > 0 && !triangles.value.null?
      count = ntri.value * 3
      data = Array(Int32).new(count) { |i| triangles.value[i] }
      {ntri.value, data}
    else
      {0, [] of Int32}
    end
  end

  def reducepoints(x, y, n_out)
    n = ensure_same_length(x, y)
    x_out = Pointer(Float64).malloc(n_out)
    y_out = Pointer(Float64).malloc(n_out)
    LibGR.reducepoints(n, float64(x), float64(y), n_out, x_out, y_out)
    {
      Array(Float64).new(n_out) { |i| x_out[i] },
      Array(Float64).new(n_out) { |i| y_out[i] },
    }
  end

  def trisurface(x, y, z)
    n = ensure_same_length(x, y, z)
    LibGR.trisurface(n, float64(x), float64(y), float64(z))
  end

  def gradient(x, y, z, nx, ny)
    u = Pointer(Float64).malloc(nx * ny)
    v = Pointer(Float64).malloc(nx * ny)
    LibGR.gradient(nx, ny, float64(x), float64(y), float64(z), u, v)
    {
      Array(Float64).new(nx * ny) { |i| u[i] },
      Array(Float64).new(nx * ny) { |i| v[i] },
    }
  end

  def quiver(x, y, u, v, color)
    LibGR.quiver(x.size, y.size, float64(x), float64(y), float64(u), float64(v), color)
  end

  def interp2(x, y, z, xq, yq, method, extrapval)
    zq = Pointer(Float64).malloc(xq.size * yq.size)
    LibGR.interp2(x.size, y.size, float64(x), float64(y), float64(z), xq.size, yq.size,
      float64(xq), float64(yq), zq, method, extrapval)
    Array(Float64).new(xq.size * yq.size) { |i| zq[i] }
  end

  def shade(x, y, lines, flip, h, xform, bins, dims)
    LibGR.shade(x.size, float64(x), float64(y), lines, flip, float64(h), xform, bins, int32(dims))
  end

  def shadepoints(x, y, xform, w, h)
    n = ensure_same_length(x, y)
    LibGR.shadepoints(n, float64(x), float64(y), xform, w, h)
  end

  def shadelines(x, y, xform, w, h)
    n = ensure_same_length(x, y)
    LibGR.shadelines(n, float64(x), float64(y), xform, w, h)
  end

  def panzoom(x, y, zoom, angle)
    LibGR.panzoom(x, y, zoom, angle, out xmin, out xmax, out ymin, out ymax)
    {xmin, xmax, ymin, ymax}
  end

  def setresamplemethod(flag)
    LibGR.setresamplemethod(flag)
  end

  def inqresamplemethod
    LibGR.inqresamplemethod(out flag)
    flag
  end

  def setborderwidth(width)
    LibGR.setborderwidth(width)
  end

  def inqborderwidth
    LibGR.inqborderwidth(out width)
    width
  end

  def setbordercolorind(color)
    LibGR.setbordercolorind(color)
  end

  def inqbordercolorind
    LibGR.inqbordercolorind(out color)
    color
  end

  def selectclipxform(transform)
    LibGR.selectclipxform(transform)
  end

  def inqclipxform
    LibGR.inqclipxform(out transform)
    transform
  end

  def inqclip
    rectangle = Array.new(4, 0.0)
    LibGR.inqclip(out indicator, rectangle)
    {indicator, rectangle}
  end

  def setprojectiontype(type)
    LibGR.setprojectiontype(type)
  end

  def inqprojectiontype
    LibGR.inqprojectiontype(out type)
    type
  end

  def setperspectiveprojection(near_plane, far_plane, fov)
    LibGR.setperspectiveprojection(near_plane, far_plane, fov)
  end

  def inqperspectiveprojection
    LibGR.inqperspectiveprojection(out near_plane, out far_plane, out fov)
    {near_plane, far_plane, fov}
  end

  def settransformationparameters(a0, a1, a2, a3, a4, a5, a6, a7, a8)
    LibGR.settransformationparameters(a0, a1, a2, a3, a4, a5, a6, a7, a8)
  end

  def inqtransformationparameters
    LibGR.inqtransformationparameters(out camera_x, out camera_y, out camera_z,
      out up_x, out up_y, out up_z, out focus_x, out focus_y, out focus_z)
    {camera_x, camera_y, camera_z, up_x, up_y, up_z, focus_x, focus_y, focus_z}
  end

  def setorthographicprojection(left, right, bottom, top, near_plane, far_plane)
    LibGR.setorthographicprojection(left, right, bottom, top, near_plane, far_plane)
  end

  def inqorthographicprojection
    LibGR.inqorthographicprojection(out left, out right, out bottom, out top, out near_plane, out far_plane)
    {left, right, bottom, top, near_plane, far_plane}
  end

  def camerainteraction(rotate_x, rotate_y, rotate_z, zoom)
    LibGR.camerainteraction(rotate_x, rotate_y, rotate_z, zoom)
  end

  def setwindow3d(xmin, xmax, ymin, ymax, zmin, zmax)
    LibGR.setwindow3d(xmin, xmax, ymin, ymax, zmin, zmax)
  end

  def inqwindow3d
    LibGR.inqwindow3d(out xmin, out xmax, out ymin, out ymax, out zmin, out zmax)
    {xmin, xmax, ymin, ymax, zmin, zmax}
  end

  def setscalefactors3d(x_axis_scale, y_axis_scale, z_axis_scale)
    LibGR.setscalefactors3d(x_axis_scale, y_axis_scale, z_axis_scale)
  end

  def inqscalefactors3d
    LibGR.inqscalefactors3d(out x_axis_scale, out y_axis_scale, out z_axis_scale)
    {x_axis_scale, y_axis_scale, z_axis_scale}
  end

  def setspace3d(phi, theta, fov, camera_distance)
    LibGR.setspace3d(phi, theta, fov, camera_distance)
  end

  def inqspace3d
    LibGR.inqspace3d(out rotation, out phi, out theta, out fov, out camera_distance)
    {rotation, phi, theta, fov, camera_distance}
  end

  def text3d(x, y, z, c, axis)
    LibGR.text3d(x, y, z, to_cchar(c), axis)
  end

  def inqtext3d(x, y, z, c, axis)
    text_bounds(16) { |tbx, tby| LibGR.inqtext3d(x, y, z, to_cchar(c), axis, tbx, tby) }
  end

  def settextencoding(encoding)
    LibGR.settextencoding(encoding)
  end

  def inqtextencoding
    LibGR.inqtextencoding(out encoding)
    encoding
  end

  def loadfont(filename)
    LibGR.loadfont(to_cchar(filename), out font_index)
    font_index
  end

  def setthreadnumber(num)
    LibGR.setthreadnumber(num)
  end

  def setpicturesizeforvolume(width, height)
    LibGR.setpicturesizeforvolume(width, height)
  end

  def setvolumebordercalculation(flag)
    LibGR.setvolumebordercalculation(flag)
  end

  def setapproximativecalculation(flag)
    LibGR.setapproximativecalculation(flag)
  end

  def inqvolumeflags
    LibGR.inqvolumeflags(out border, out max_threads, out width, out height, out approximation)
    {border, max_threads, width, height, approximation}
  end

  def inqvpsize
    LibGR.inqvpsize(out width, out height, out device_pixel_ratio)
    {width, height, device_pixel_ratio}
  end

  def polygonmesh3d(x, y, z, faces, colors)
    npoints = ensure_same_length(x, y, z)
    LibGR.polygonmesh3d(npoints, float64(x), float64(y), float64(z), colors.size, int32(faces), int32(colors))
  end

  def setmathfont(font)
    LibGR.setmathfont(font)
  end

  def inqmathfont
    LibGR.inqmathfont(out font)
    font
  end

  def setclipregion(region)
    LibGR.setclipregion(region)
  end

  def inqclipregion
    LibGR.inqclipregion(out region)
    region
  end

  def setclipsector(start_angle, end_angle)
    LibGR.setclipsector(start_angle, end_angle)
  end

  def inqclipsector
    LibGR.inqclipsector(out start_angle, out end_angle)
    {start_angle, end_angle}
  end

  def settextoffset(xoff, yoff)
    LibGR.settextoffset(xoff, yoff)
  end

  def getformat(origin, min, max, tick_width, major)
    raise ArgumentError.new("tick_width must be positive") unless tick_width > 0
    LibGR.getformat(out reference, origin, min, max, tick_width, major)
    reference
  end

  def ftoa(value, reference : LibGR::FormatReferenceT? = nil)
    ref = reference || LibGR::FormatReferenceT.new
    raise ArgumentError.new("invalid decimal precision") unless 0 <= ref.decimal_digits <= 255
    buffer = uninitialized UInt8[512]
    ptr = reference ? pointerof(ref) : Pointer(LibGR::FormatReferenceT).null
    String.new(LibGR.ftoa(buffer.to_unsafe, value, ptr))
  end

  def version
    String.new(LibGR.version)
  end
end
