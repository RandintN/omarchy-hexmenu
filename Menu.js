.pragma library

// Slots in the order they are drawn: the center, then clockwise from the
// upper left, which is where the keys sit around K.
var SLOTS = ["K", "I", "O", "L", ".", ",", "J"]

// An action does one of:
//   open: "layer"      shows another layer
//   search: true       starts the search
//   grid: true         starts the pointer grid
//   run: ["cmd", ...]  starts a program, never through a shell
//   hypr: "expr"       dispatches a Hyprland expression
// repeat keeps the menu open, and lets a held key fire again. words are extra
// search terms. layout names the tiled layout the action needs.
var DEFAULTS = {
  root: {
    "K": { id: "search", icon: "󰍉", search: true },
    "I": { id: "group.windows", icon: "󰖯", open: "windows" },
    "O": { id: "group.workspaces", icon: "󰕮", open: "workspaces" },
    "L": { id: "group.apps", icon: "󰀻", open: "apps" },
    ".": { id: "group.system", icon: "󰒓", open: "system" },
    ",": { id: "group.capture", icon: "󰄀", open: "capture" },
    "J": { id: "group.media", icon: "󰎈", open: "media" }
  },
  windows: {
    "K": { id: "win.center", icon: "󰘖", hypr: "hl.dsp.window.center()" },
    "I": { id: "win.fullscreen", icon: "󰊓", hypr: "hl.dsp.window.fullscreen({ mode = \"fullscreen\" })", words: "maximize" },
    "O": { id: "win.float", icon: "󰖲", hypr: "hl.dsp.window.float({ action = \"toggle\" })", words: "tile" },
    "L": { id: "win.split", icon: "󰯌", hypr: "hl.dsp.layout(\"togglesplit\")", layout: "dwindle" },
    ".": { id: "win.scratch", icon: "󰮫", hypr: "hl.dsp.workspace.toggle_special(\"scratchpad\")", words: "scratchpad" },
    ",": { id: "win.close", icon: "󰅖", hypr: "hl.dsp.window.close()", words: "quit kill" },
    "J": { id: "win.next", icon: "󰒭", hypr: "hl.dsp.window.cycle_next()", repeat: true, words: "cycle" }
  },
  workspaces: {
    "K": { id: "ws.5", icon: "5", hypr: "o.workspaces.focus(5)", words: "workspace" },
    "I": { id: "ws.1", icon: "1", hypr: "o.workspaces.focus(1)", words: "workspace" },
    "O": { id: "ws.2", icon: "2", hypr: "o.workspaces.focus(2)", words: "workspace" },
    "L": { id: "ws.3", icon: "3", hypr: "o.workspaces.focus(3)", words: "workspace" },
    ".": { id: "ws.4", icon: "4", hypr: "o.workspaces.focus(4)", words: "workspace" },
    ",": { id: "ws.next", icon: "󰁔", hypr: "hl.dsp.focus({ workspace = \"r+1\" })", repeat: true, words: "workspace" },
    "J": { id: "ws.prev", icon: "󰁍", hypr: "hl.dsp.focus({ workspace = \"r-1\" })", repeat: true, words: "workspace" }
  },
  apps: {
    "K": { id: "app.launcher", icon: "󱓞", run: ["omarchy-menu", "toggle", "apps"], words: "applications" },
    "I": { id: "app.browser", icon: "󰖟", run: ["omarchy-launch-browser"], words: "web internet" },
    "O": { id: "app.terminal", icon: "󰆍", run: ["omarchy-launch-terminal"], words: "shell console" },
    "L": { id: "app.files", icon: "󰉋", run: ["omarchy-launch-files"], words: "folder" },
    ".": { id: "app.editor", icon: "󰷈", run: ["omarchy-launch-editor"], words: "text code" },
    ",": { id: "app.agent", icon: "󰚩", run: ["omarchy-agent", "--pick"], words: "ai" },
    "J": { id: "app.menu", icon: "󰍜", run: ["omarchy-menu", "toggle", "root"] }
  },
  system: {
    "K": { id: "sys.themes", icon: "󰏘", run: ["omarchy-menu", "toggle", "appearance.theme"], words: "appearance colors" },
    "I": { id: "sys.bright_up", icon: "󰃠", run: ["omarchy-brightness-display", "+5%"], repeat: true, words: "brightness" },
    "O": { id: "sys.bright_down", icon: "󰃞", run: ["omarchy-brightness-display", "5%-"], repeat: true, words: "brightness" },
    "L": { id: "sys.click", icon: "󰆿", grid: true, words: "mouse pointer cursor grid" },
    ".": { id: "sys.network", icon: "󰤨", run: ["omarchy-shell", "shell", "toggle", "omarchy.network"], words: "wifi internet" },
    ",": { id: "sys.lock", icon: "󰌾", run: ["omarchy-system-lock"], words: "screen" },
    "J": { id: "sys.nightlight", icon: "󰖔", run: ["omarchy-toggle-nightlight"], words: "blue light" }
  },
  capture: {
    "K": { id: "cap.color", icon: "󰈊", run: ["omarchy-capture-color"], words: "picker eyedropper" },
    "I": { id: "cap.screenshot", icon: "󰄀", run: ["omarchy-capture-screenshot"], words: "print" },
    "O": { id: "cap.record", icon: "󰻃", run: ["omarchy-capture-screenrecording", "--fullscreen"], words: "video screen" },
    "L": { id: "cap.clipboard", icon: "󰅌", run: ["omarchy-shell", "shell", "toggle", "omarchy.clipboard"], words: "copy paste history" },
    ".": { id: "cap.emojis", icon: "󰞅", run: ["omarchy-shell", "shell", "toggle", "omarchy.emojis"], words: "smiley" },
    ",": { id: "cap.stop", icon: "󰓛", run: ["omarchy-capture-screenrecording", "--stop-recording"], words: "video recording" },
    "J": { id: "cap.ocr", icon: "󰊄", run: ["omarchy-capture-text"], words: "text extract" }
  },
  media: {
    "K": { id: "media.play", icon: "󰐊", run: ["playerctl", "play-pause"], repeat: true, words: "pause music" },
    "I": { id: "media.vol_up", icon: "󰝝", run: ["omarchy-audio-output-volume", "raise"], repeat: true, words: "volume louder" },
    "O": { id: "media.vol_down", icon: "󰝞", run: ["omarchy-audio-output-volume", "lower"], repeat: true, words: "volume quieter" },
    "L": { id: "media.next", icon: "󰒭", run: ["playerctl", "next"], repeat: true, words: "music track" },
    ".": { id: "media.mute", icon: "󰖁", run: ["omarchy-audio-output-volume", "mute-toggle"], repeat: true, words: "sound silence" },
    ",": { id: "media.dictation", icon: "󰍬", run: ["omarchy-dictation", "toggle"], words: "voice" },
    "J": { id: "media.prev", icon: "󰒮", run: ["playerctl", "previous"], repeat: true, words: "music track" }
  }
}

// Longest hexmenu.json that is read, in characters.
var MAX_FILE = 256 * 1024

function isObject(value) { return !!value && typeof value === "object" && !Array.isArray(value) }
function isText(value, max) { return typeof value === "string" && value.length > 0 && value.length <= max }

// What an entry of the user's file does, or null when it names no valid action.
function actionOf(entry) {
  if (isText(entry.open, 40)) return { open: entry.open }
  if (entry.search === true) return { search: true }
  if (entry.grid === true) return { grid: true }
  if (isText(entry.hypr, 1000)) return { hypr: entry.hypr }
  if (Array.isArray(entry.run) && entry.run.length > 0 && entry.run.length <= 64
      && entry.run.every(function(arg) { return typeof arg === "string" && arg.length <= 4000 }) && entry.run[0])
    return { run: entry.run.slice() }
  return null
}

// The defaults with the user's file laid over them, slot by slot. An entry
// keeps what it leaves out (label, icon, repeat) from the slot it replaces;
// null empties the slot. Returns { menu, grid, problems }, with grid as it
// stands in the file.
function build(text) {
  var menu = {}, problems = []
  for (var name in DEFAULTS) menu[name] = Object.assign({}, DEFAULTS[name])
  if (!String(text || "").trim()) return { menu: menu, problems: problems }

  if (text.length > MAX_FILE) return { menu: menu, problems: ["longer than " + MAX_FILE + " characters"] }

  var file
  try { file = JSON.parse(text) } catch (e) { return { menu: menu, problems: ["not valid JSON: " + e.message] } }
  if (!isObject(file)) return { menu: menu, problems: ["not an object"] }
  if (file.menu !== undefined && !isObject(file.menu)) problems.push("menu: not an object")
  if (!isObject(file.menu)) return { menu: menu, grid: file.grid, problems: problems }

  Object.keys(file.menu).slice(0, 50).forEach(function(layer) {
    // Such as __proto__, which would change every object in the shell.
    if (layer in Object.prototype) { problems.push(layer + ": not a usable layer name"); return }
    var slots = file.menu[layer]
    if (!isObject(slots)) { problems.push(layer + ": not an object"); return }
    var target = menu[layer] = menu[layer] || {}
    Object.keys(slots).forEach(function(key) {
      var slot = key.toUpperCase(), entry = slots[key], where = layer + "." + key
      if (SLOTS.indexOf(slot) < 0) { problems.push(where + ": not one of " + SLOTS.join(" ")); return }
      if (entry === null) { delete target[slot]; return }
      if (!isObject(entry)) { problems.push(where + ": not an object"); return }
      var before = target[slot] || {}, action = actionOf(entry)
      if (!action) { problems.push(where + ": needs run, hypr, open, search or grid"); return }
      if (!isText(entry.label, 60) && !before.id) { problems.push(where + ": needs a label"); return }
      var next = Object.assign({
        id: before.id || "", icon: isText(entry.icon, 4) ? entry.icon : before.icon || "",
        repeat: typeof entry.repeat === "boolean" ? entry.repeat : before.repeat === true,
        words: isText(entry.words, 200) ? entry.words : entry.label ? "" : before.words || ""
      }, action)
      if (isText(entry.label, 60)) { next.label = entry.label; next.id = "" }
      target[slot] = next
    })
  })
  for (var from in menu) for (var at in menu[from]) {
    var opens = menu[from][at].open
    if (opens && !Object.prototype.hasOwnProperty.call(menu, opens)) { problems.push(from + "." + at + ": no layer named " + opens); delete menu[from][at] }
  }
  return { menu: menu, grid: file.grid, problems: problems }
}

// The programs the menu starts, each once.
function programs(menu) {
  var found = []
  for (var layer in menu) for (var key in menu[layer]) {
    var run = menu[layer][key].run
    if (run && found.indexOf(run[0]) < 0) found.push(run[0])
  }
  return found
}

// ---------------------------------------------------------------- search

function fold(text) {
  return String(text || "").normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase()
}

// Every action reachable from the root, each layer once, as
// { item, label, group } with label and group in the shown language.
function index(menu, labelOf) {
  var list = [], seen = { root: true }, queue = [{ layer: "root", group: "" }]
  while (queue.length) {
    var here = queue.shift()
    SLOTS.forEach(function(key) {
      var item = menu[here.layer] && menu[here.layer][key]
      if (!item || item.search) return
      var label = labelOf(item)
      if (item.open) {
        if (seen[item.open]) return
        seen[item.open] = true
        queue.push({ layer: item.open, group: label })
      }
      list.push({ item: item, label: label, group: here.group,
        foldedLabel: fold(label), foldedGroup: fold(here.group), foldedWords: fold((item.words || "") + " " + (item.id || "").replace(/[._]/g, " ")) })
    })
  }
  return list
}

function wordStart(text, at) { return at === 0 || /[^a-z0-9]/.test(text.charAt(at - 1)) }

// How well a term sits in a text as a whole piece: 0 for not at all.
function pieceScore(text, term) {
  var at = text.indexOf(term)
  if (at < 0) return 0
  if (text === term) return 1000
  if (at === 0) return 900 - Math.min(50, text.length - term.length)
  while (at >= 0) {
    if (wordStart(text, at)) return 800
    at = text.indexOf(term, at + 1)
  }
  return 600
}

// The letters of a term in order but apart, as in "tlch" for "tela cheia".
// Runs and word starts count for it, gaps against it.
function looseScore(text, term) {
  if (term.length < 2) return 0
  var best = 0
  for (var start = text.indexOf(term.charAt(0)); start >= 0; start = text.indexOf(term.charAt(0), start + 1)) {
    var score = 300 + (wordStart(text, start) ? 60 : 0), last = start, i = 1
    for (; i < term.length; i++) {
      var at = text.indexOf(term.charAt(i), last + 1)
      if (at < 0) break
      score += at === last + 1 ? 30 : wordStart(text, at) ? 25 : -12 * (at - last - 1)
      last = at
    }
    if (i === term.length) best = Math.max(best, score)
  }
  return best > 200 ? Math.min(best, 590) : 0
}

function termScore(entry, term) {
  return Math.max(
    pieceScore(entry.foldedLabel, term),
    looseScore(entry.foldedLabel, term),
    pieceScore(entry.foldedWords, term) * 0.6,
    pieceScore(entry.foldedGroup, term) * 0.5,
    looseScore(entry.foldedGroup, term) * 0.3)
}

// The best matches first; every term has to match somewhere.
function search(entries, query, limit) {
  var terms = fold(query).split(/\s+/).filter(Boolean).slice(0, 8)
  if (!terms.length) return entries.slice(0, limit)
  return entries.map(function(entry, order) {
    var total = 0
    for (var i = 0; i < terms.length; i++) {
      var score = termScore(entry, terms[i])
      if (!score) return null
      total += score
    }
    return { entry: entry, score: total, order: order }
  }).filter(Boolean)
    .sort(function(a, b) { return b.score - a.score || a.order - b.order })
    .slice(0, limit).map(function(hit) { return hit.entry })
}
