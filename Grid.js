.pragma library

// The grid that reaches any point of the screen by halving it: each key keeps
// one quarter, and the cursor sits in the middle of what is left.
var DEFAULTS = { cells: "HJKL", nudge: 10, autoClick: 24, maxDepth: 6 }
var MIN_SIDE = 10
// Keys the grid needs for itself, so no quarter can have them.
var RESERVED = "MVR"

function number(value, low, high, fallback) {
  return typeof value === "number" && value >= low && value <= high ? value : fallback
}

// The user's options, checked. Returns { options, problems }.
function options(raw) {
  var problems = [], out = Object.assign({}, DEFAULTS)
  if (raw === undefined) return { options: out, problems: problems }
  if (!raw || typeof raw !== "object" || Array.isArray(raw)) return { options: out, problems: ["grid: not an object"] }
  if (raw.cells !== undefined) {
    var cells = String(raw.cells).toUpperCase()
    var distinct = cells.split("").every(function(key, at) { return cells.indexOf(key) === at && RESERVED.indexOf(key) < 0 })
    if (/^[A-Z0-9]{4}$/.test(cells) && distinct) out.cells = cells
    else problems.push("grid.cells: needs four different letters or digits, none of " + RESERVED.split("").join(" "))
  }
  out.nudge = Math.round(number(raw.nudge, 1, 200, out.nudge))
  out.autoClick = number(raw.autoClick, 0, 500, out.autoClick)
  out.maxDepth = Math.round(number(raw.maxDepth, 0, 12, out.maxDepth))
  return { options: out, problems: problems }
}

function middle(area) { return { x: area.x + area.width / 2, y: area.y + area.height / 2 } }

function inside(state, point) {
  return { x: Math.max(0, Math.min(state.width - 1, point.x)), y: Math.max(0, Math.min(state.height - 1, point.y)) }
}

function start(width, height) {
  var area = { x: 0, y: 0, width: width, height: height }
  return { width: width, height: height, area: area, cursor: middle(area), history: [] }
}

function quarter(area, index) {
  var w = area.width / 2, h = area.height / 2
  return { x: area.x + (index % 2) * w, y: area.y + (index > 1 ? h : 0), width: w, height: h }
}

function select(state, index) {
  var chosen = quarter(state.area, index), center = middle(chosen)
  var w = Math.max(MIN_SIDE, chosen.width), h = Math.max(MIN_SIDE, chosen.height)
  return Object.assign({}, state, {
    area: {
      x: Math.max(0, Math.min(state.width - w, center.x - w / 2)),
      y: Math.max(0, Math.min(state.height - h, center.y - h / 2)), width: w, height: h
    },
    cursor: inside(state, center),
    history: state.history.concat([{ area: state.area, cursor: state.cursor }])
  })
}

function undo(state) {
  if (!state.history.length) return state
  return Object.assign({}, state, state.history[state.history.length - 1], { history: state.history.slice(0, -1) })
}

function nudge(state, dx, dy) {
  return Object.assign({}, state, { cursor: inside(state, { x: state.cursor.x + dx, y: state.cursor.y + dy }) })
}

// Whether an area this deep is small enough to click without asking.
function clicks(area, depth, options) {
  return (options.autoClick > 0 && Math.min(area.width, area.height) <= options.autoClick)
    || (options.maxDepth > 0 && depth >= options.maxDepth)
}

function arrived(state, options) { return clicks(state.area, state.history.length, options) }
function nextClicks(state, options) { return clicks(quarter(state.area, 0), state.history.length + 1, options) }

// ---------------------------------------------------------------- pointer
// Hyprland expressions, built from numbers only. A button change reaches the
// client with the next pointer event, so each is followed by a move to where
// the pointer already is.

var BUTTONS = { left: 272, right: 273, middle: 274 }

function moveCall(point) {
  return "hl.dispatch(hl.dsp.cursor.move({ x = " + Math.round(point.x) + ", y = " + Math.round(point.y) + " }))"
}

function buttonCall(button, state) {
  return "hl.dispatch(hl.dsp.send_key_state({ mods = \"\", key = \"mouse:" + BUTTONS[button] + "\", state = \"" + state + "\" }))"
}

function later(ms, body) { return "hl.timer(function() " + body + " end, { timeout = " + ms + ", type = \"oneshot\" })" }
function call(body) { return "function() " + body + " end" }

// Remembers where the cursor is, for restore(). Kept in Hyprland, so that it
// is read before the first move without waiting for an answer.
function remember() { return call("hexmenu_cursor = hl.get_cursor_pos()") }
var BACK = "if hexmenu_cursor then hl.dispatch(hl.dsp.cursor.move({ x = hexmenu_cursor.x, y = hexmenu_cursor.y })) end"
function restore() { return call(BACK) }

function move(point) { return call(moveCall(point)) }

// The command that drags from one point to another. Omarchy's own, because
// Hyprland's cursor.move is not seen by windows while a button is held.
function drag(from, to) {
  return ["omarchy", "agent", "computer", "drag"]
    .concat([from.x, from.y, to.x, to.y].map(function(value) { return String(Math.round(value)) }), "--foreground")
}

// Runs in Hyprland's own timers: the overlay has to be gone before the click,
// and the shell unloads the plugin with it.
function click(point, button) {
  var move = moveCall(point)
  return call(later(60, [move, buttonCall(button, "down"), move,
    later(40, [buttonCall(button, "up"), move].join(" "))].join(" ")))
}
