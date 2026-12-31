// Run with: node tests/grid.test.cjs
const fs = require("fs"), path = require("path"), assert = require("assert"), vm = require("vm")
const G = vm.createContext({})
vm.runInContext(fs.readFileSync(path.join(__dirname, "..", "Grid.js"), "utf8").replace(".pragma library", ""), G)
const plain = value => JSON.parse(JSON.stringify(value))
const std = G.DEFAULTS

// Going for the nearest quarter ends within half of the last area.
for (const [x, y] of [[0, 0], [2559, 0], [0, 1439], [2559, 1439], [1280, 720], [1900, 40]]) {
  let s = G.start(2560, 1440), steps = 0
  while (!G.arrived(s, std)) {
    const near = [0, 1, 2, 3].map(i => G.middle(G.quarter(s.area, i))).map((c, i) => [Math.hypot(c.x - x, c.y - y), i]).sort((a, b) => a[0] - b[0])[0][1]
    s = G.select(s, near); steps++
  }
  assert.equal(steps, 6)
  assert(Math.abs(s.cursor.x - x) <= 20 && Math.abs(s.cursor.y - y) <= 12, `${x},${y}`)
}

// The step before the last one says so; undo and nudge keep to the screen.
let s = G.start(2560, 1440)
for (let i = 0; i < 5; i++) { assert.equal(G.nextClicks(s, std), false); s = G.select(s, 3) }
assert.equal(G.nextClicks(s, std), true)
for (let i = 0; i < 5; i++) s = G.undo(s)
assert.deepEqual(plain(s), plain(G.start(2560, 1440)))
assert.equal(G.undo(s), s)
assert.equal(G.nudge(s, 99999, 0).cursor.x, 2559)
assert.equal(G.nudge(s, 0, -99999).cursor.y, 0)
// Without limits it never clicks by itself, and the area stops shrinking.
const never = Object.assign({}, std, { autoClick: 0, maxDepth: 0 })
for (let i = 0; i < 30; i++) { s = G.select(s, 0); assert.equal(G.arrived(s, never), false) }
assert.equal(s.area.width, 10)

// Options are checked one by one.
assert.deepEqual(plain(G.options(undefined)), { options: plain(std), problems: [] })
assert.equal(G.options({ cells: "uijk" }).options.cells, "UIJK")
for (const cells of ["HJK", "HHKL", "HJKM", "HJK;", 5]) {
  assert.equal(G.options({ cells }).options.cells, "HJKL")
  assert.equal(G.options({ cells }).problems.length, 1)
}
assert.equal(G.options({ nudge: "1); evil(" }).options.nudge, 10)
assert.equal(G.options([]).problems.length, 1)

// Every button change is followed by a move, or the client would not see it.
for (const text of [G.click({ x: 1.6, y: 2 }, "right"), G.click({ x: 1, y: 2 }, "left")])
  assert(!/send_key_state\([^)]*\)\)(?! hl\.dispatch\(hl\.dsp\.cursor\.move)/.test(text), text)
assert(G.click({ x: 1.6, y: 2 }, "right").includes("x = 2, y = 2") && G.click({ x: 1, y: 2 }, "right").includes("mouse:273"))
assert.deepEqual(plain(G.drag({ x: 1.6, y: 2 }, { x: 3, y: 4 })), ["omarchy", "agent", "computer", "drag", "2", "2", "3", "4", "--foreground"])
console.log("ok")
