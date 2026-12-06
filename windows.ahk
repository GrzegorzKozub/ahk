; https://www.autohotkey.com/docs/v2/

#NoTrayIcon
#SingleInstance Force

SetWinDelay 10 ; delay after each window command, default 100 ms

^#o:: fixAll
^#w:: fixActive
^#c:: centerActive
^#f:: tileActive tileFull
^#h:: tileActive tileLeft
^#j:: tileActive tileDown
^#k:: tileActive tileUp
^#l:: tileActive tileRight

init

init() {
  global config := []
  addConfig(big, [
    { title: "Agents" }, ; vscode
    { title: "Brave" },
    { title: "DevTools" }, ; Brave
    { title: "DisplayCAL" },
    { title: "Edge" },
    { title: "LM Studio" },
    { title: "Microsoft Visual Studio" },
    { title: "NTLite" },
    { title: "Remote Desktop Connection" },
    { title: "SQL Server Management Studio" },
    { title: "SQL Server Profiler" },
    { title: "Visual Studio Code" },
    { class: "Zed::Window" },
  ])
  addConfig(bigMedium, [
    { title: "Steam" },
    { title: "Ubisoft Connect" },
  ])
  addConfig(medium, [
    { title: "AMD Software" },
    { title: "DLSS Swapper" },
    { title: "Event Viewer" },
    { title: "Fan Control" },
    { title: "Firewall" },
    { title: "HxD" },
    { title: "Intel® Graphics Software" },
    { title: "Microsoft Store" },
    { title: "NVIDIA" },
    { title: "NVIDIA G-SYNC Tweaks" },
    { title: "NVIDIA PROFILE INSPECTOR" },
    { title: "OBS" },
    { title: "Obsidian" },
    { title: "ONLYOFFICE" },
    { title: "Paint" },
    { title: "Partition Expert" },
    { title: "Photos" },
    { title: "Realtek Audio Console" },
    { title: "Registry Editor" },
    { title: "SQL Server Configuration Manager" },
    { title: "Settings" },
    { title: "ShareX - Image Editor" },
    { title: "Snipping Tool" },
    { class: "SUMATRA_PDF_FRAME" }, ; SumatraPDF
    { class: "TASEScene" }, ; AIMP music library
    { title: "TIDAL" },
    { title: "Task Scheduler" },
    { title: "Total Commander" },
    { title: "Windows Security" },
    { title: "paint.net" },
    { title: "qBittorrent" },
  ])
  addConfig(mediumSmall, [
    { title: "KeePassXC" },
    { title: "shadPS4" },
  ])
  addConfig(small, [
    { title: "Device Manager" },
    { title: "Disk Management" },
    { title: "Find Files" }, ; Total Commander
    { class: "FM" }, ; 7-Zip
    { title: "HWiNFO" },
    { title: "ImageGlass" },
    { title: "Lister" }, ; Total Commander
    { title: "Local Group Policy Editor" },
    { title: "LocalSend" },
    { title: "LockHunter" },
    { title: "Multi-Rename Tool" }, ; Total Commander
    { title: "Notepad" },
    { title: "Resource Hacker" },
    { title: "Services" },
    { title: "ShareX" },
    { class: "SumatraWgDefaultWinClass" }, ; SumatraPDF Documentation
    { title: "Synchronize directories" }, ; Total Commander
    { title: "Task Manager" },
    { title: "curve editor" }, ; Afterburner
    { title: "hardware monitor" }, ; Afterburner
  ])
  addConfig(aimp, [
    { class: "TAIMPMainForm" }, ; AIMP main window
  ])
}

addConfig(fix, size) {
  for cfg in size {
    cfg.fix := fix.Bind()
    config.Push cfg
  }
}

fixAll() {
  for hwnd in WinGetList(, , "Program Manager")
    fix hwnd
}

fixActive() => fix(WinGetID("A"))

centerActive() {
  focusActive
  desktop := getDesktop()
  WinRestore
  WinGetPos(, , &width, &height)
  WinMove desktop.x + desktop.width / 2 - width / 2, desktop.y + desktop.height / 2 - height / 2, width, height
}

tileActive(where) {
  focusActive
  where.Call
}

focusActive() => WinWait(WinGetID("A"))

fix(hwnd) {
  cfg := findConfig(hwnd)
  if cfg {
    WinWait hwnd ; https://www.autohotkey.com/docs/v2/misc/WinTitle.htm#LastFoundWindow
    cfg.fix.Call()
  }
}

findConfig(hwnd) {
  class := WinGetClass(hwnd), title := WinGetTitle(hwnd)
  for cfg in config
    if HasProp(cfg, "class") && RegExMatch(class, cfg.class) || HasProp(cfg, "title") && RegExMatch(title, cfg.title)
      return cfg
}

big() => onUhd() ? center(12, 14) : center(14, 14.5)
bigMedium() => onUhd() ? center(10.5, 13) : center(13, 13.5)
medium() => onUhd() ? center(9, 12) : center(12, 12.5)
mediumSmall() => onUhd() ? center(7.5, 11) : center(11, 11.5)
small() => onUhd() ? center(6, 10) : center(10, 10.5)
aimp() => onUhd() ? center(4.5, 9) : center(6, 11.5)

onUhd() {
  bounds := getMonitor().bounds
  return bounds.width = 3840 && bounds.height = 2160
}

center(width, height) => move(getCenterTile(width, height))

getCenterTile(width, height) {
  static step := 16
  desktop := getDesktop()
  return Tile(
    ((desktop.width / step) * ((step - width) / 2)) + desktop.x,
    ((desktop.height / step) * ((step - height) / 2)) + desktop.y,
    (desktop.width / step) * width,
    (desktop.height / step) * height,
  )
}

tileFull() {
  getTilingSetup &now, &tiles
  if tiles.full.equal(now)
    return
  move tiles.full
}

tileLeft() {
  getTilingSetup &now, &tiles
  if tiles.left.equal(now) || tiles.leftDown.equal(now) || tiles.leftUp.equal(now)
    return
  tiles.down.equal(now) && move(tiles.leftDown) ||
    tiles.up.equal(now) && move(tiles.leftUp) ||
    tiles.right.equal(now) && move(tiles.full) ||
    tiles.rightDown.equal(now) && move(tiles.down) ||
    tiles.rightUp.equal(now) && move(tiles.up) ||
    move(tiles.left)
}

tileDown() {
  getTilingSetup &now, &tiles
  if tiles.down.equal(now) || tiles.leftDown.equal(now) || tiles.rightDown.equal(now)
    return
  tiles.up.equal(now) && move(tiles.full) ||
    tiles.left.equal(now) && move(tiles.leftDown) ||
    tiles.right.equal(now) && move(tiles.rightDown) ||
    tiles.leftUp.equal(now) && move(tiles.left) ||
    tiles.rightUp.equal(now) && move(tiles.right) ||
    move(tiles.down)
}

tileUp() {
  getTilingSetup &now, &tiles
  if tiles.up.equal(now) || tiles.leftUp.equal(now) || tiles.rightUp.equal(now)
    return
  tiles.down.equal(now) && move(tiles.full) ||
    tiles.left.equal(now) && move(tiles.leftUp) ||
    tiles.right.equal(now) && move(tiles.rightUp) ||
    tiles.leftDown.equal(now) && move(tiles.left) ||
    tiles.rightDown.equal(now) && move(tiles.right) ||
    move(tiles.up)
}

tileRight() {
  getTilingSetup &now, &tiles
  if tiles.right.equal(now) || tiles.rightDown.equal(now) || tiles.rightUp.equal(now)
    return
  tiles.down.equal(now) && move(tiles.rightDown) ||
    tiles.up.equal(now) && move(tiles.rightUp) ||
    tiles.left.equal(now) && move(tiles.full) ||
    tiles.leftDown.equal(now) && move(tiles.down) ||
    tiles.leftUp.equal(now) && move(tiles.up) ||
    move(tiles.right)
}

getTilingSetup(&now, &tiles) {
  WinGetPos &x, &y, &width, &height
  now := Tile(x, y, width, height), tiles := getTiles()
}

getTiles() {
  static gap := 25, step := 2, master := 1
  desktop := getDesktop()
  xLeft := desktop.x + gap
  xRight := desktop.x + (desktop.width / step * master) + (gap * 0.5)
  yDown := desktop.y + (desktop.height / 2) + (gap * 0.5)
  yUp := desktop.y + gap
  widthFull := desktop.width - (gap * 2)
  widthLeft := (desktop.width / step * master) - (gap * 1.5)
  widthRight := (desktop.width / step * (step - master)) - (gap * 1.5)
  heightFull := (desktop.height) - (gap * 2)
  heightHalf := (desktop.height / 2) - (gap * 1.5)
  return {
    full: Tile(xLeft, yUp, widthFull, heightFull),
    left: Tile(xLeft, yUp, widthLeft, heightFull),
    right: Tile(xRight, yUp, widthRight, heightFull),
    down: Tile(xLeft, yDown, widthFull, heightHalf),
    up: Tile(xLeft, yUp, widthFull, heightHalf),
    leftDown: Tile(xLeft, yDown, widthLeft, heightHalf),
    leftUp: Tile(xLeft, yUp, widthLeft, heightHalf),
    rightDown: Tile(xRight, yDown, widthRight, heightHalf),
    rightUp: Tile(xRight, yUp, widthRight, heightHalf),
  }
}

move(target) {
  WinRestore
  WinMove target.x, target.y, target.width, target.height
  return true
}

getDesktop() => getMonitor().work

getMonitor() {
  static MONITOR_DEFAULTTONEAREST := 2, MONITOR_DEFAULTTOPRIMARY := 1
  try
    monitorHandle := DllCall("MonitorFromWindow", "Ptr", WinGetID(), "UInt", MONITOR_DEFAULTTONEAREST, "Ptr")
  catch
    monitorHandle := DllCall("MonitorFromPoint", "Int64", 0, "UInt", MONITOR_DEFAULTTOPRIMARY, "Ptr")
  NumPut("UInt", 40, monitorInfo := Buffer(40, 0))
  if !DllCall("GetMonitorInfo", "Ptr", monitorHandle, "Ptr", monitorInfo)
    return getPrimaryMonitor()
  rect(offset) {
    left := NumGet(monitorInfo, offset, "Int"), top := NumGet(monitorInfo, offset + 4, "Int")
    right := NumGet(monitorInfo, offset + 8, "Int"), bottom := NumGet(monitorInfo, offset + 12, "Int")
    return Tile(left, top, right - left, bottom - top)
  }
  return { bounds: rect(4), work: rect(20) }
}

getPrimaryMonitor() {
  primary := MonitorGetPrimary()
  MonitorGet primary, &left, &top, &right, &bottom
  MonitorGetWorkArea primary, &workLeft, &workTop, &workRight, &workBottom
  return {
    bounds: Tile(left, top, right - left, bottom - top),
    work: Tile(workLeft, workTop, workRight - workLeft, workBottom - workTop),
  }
}

class Tile {
  __New(x, y, width, height) {
    this.x := x, this.y := y, this.width := width, this.height := height
  }

  equal(that) => Abs(this.x - that.x) <= 1 && Abs(this.y - that.y) <= 1 &&
    Abs(this.width - that.width) <= 1 && Abs(this.height - that.height) <= 1
}
