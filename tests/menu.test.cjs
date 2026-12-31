// Run with: node tests/menu.test.cjs
const fs = require("fs"), path = require("path"), assert = require("assert"), vm = require("vm")
const root = path.join(__dirname, "..")
const M = vm.createContext({})
vm.runInContext(fs.readFileSync(path.join(root, "Menu.js"), "utf8").replace(".pragma library", ""), M)
const read = lang => JSON.parse(fs.readFileSync(path.join(root, "i18n", lang + ".json"), "utf8"))
const en = read("en"), pt = read("pt-BR")
const plain = value => JSON.parse(JSON.stringify(value))
const indexIn = (words, menu) => M.index(menu || M.build("").menu, item => item.label || words[item.id])
const find = (words, query) => plain(M.search(indexIn(words), query, 7)).map(hit => hit.item.id)

// Every default is labelled in both languages, and nothing is left over.
assert.deepEqual(Object.keys(en).sort(), Object.keys(pt).sort())
for (const layer of Object.values(M.DEFAULTS)) for (const item of Object.values(layer)) assert(en[item.id], item.id)
assert.equal(find(pt, "mouse")[0], "sys.click")
assert.equal(Object.values(M.DEFAULTS).every(layer => Object.keys(layer).length === 7), true)

// The search covers every submenu, whatever the language, accents or gaps.
assert.equal(indexIn(en).length, 48)
assert.equal(find(en, "ocr")[0], "cap.ocr")
assert.equal(find(en, "lock")[0], "sys.lock")
assert.equal(find(en, "wifi")[0], "sys.network")
assert.equal(find(pt, "midia")[0], "group.media")
assert.equal(find(pt, "espacos")[0], "group.workspaces")
assert.equal(find(pt, "tlch")[0], "win.fullscreen")
assert.equal(find(pt, "bloq")[0], "sys.lock")
assert.equal(find(pt, "midia prox")[0], "media.next")
assert.equal(find(pt, "volume").slice(0, 2).sort().join(), "media.vol_down,media.vol_up")
assert.deepEqual(find(en, "zzqx"), [])
assert.equal(find(en, "").length, 7)
assert.equal(find(en, "(.*[").length, 0)

// The user's file replaces slots, keeps what it leaves out, and is checked.
const built = M.build(JSON.stringify({ menu: {
  root: { K: { label: "Click", icon: "x", run: ["hexgrid"] }, J: null, I: { open: "nowhere", label: "Bad" } },
  system: { I: { run: ["edr", "+5%"] }, Q: { run: ["x"] }, L: { label: "Odd", run: "rm -rf" } },
  mine: { K: { label: "Hello", run: ["hello"] } },
  apps: { K: { label: "Mine", open: "mine" } } } }))
assert.deepEqual(plain(built.menu.root.K), { id: "", icon: "x", repeat: false, words: "", run: ["hexgrid"], label: "Click" })
assert.equal(built.menu.root.J, undefined)
assert.equal(built.menu.root.I, undefined)
assert.equal(built.menu.system.I.id, "sys.bright_up")
assert.equal(built.menu.system.I.repeat, true)
assert.equal(built.menu.system.L.id, "sys.click")
assert.equal(built.problems.length, 3)
assert(M.search(indexIn(en, built.menu), "hello", 7).length)
assert.equal(M.DEFAULTS.root.K.search, true)
assert.equal(M.build("{oops").problems.length, 1)
assert.equal(M.build("[]").problems.length, 1)
assert.deepEqual(plain(M.build('{"grid":{"nudge":5}}').grid), { nudge: 5 })
assert.equal(M.build('{"grid":{"nudge":5}}').problems.length, 0)
assert.equal(M.build('{"menu":{"root":{"K":{"grid":true}}}}').menu.root.K.grid, true)
assert(M.programs(built.menu).includes("hexgrid"))
// Layers that open each other end.
const loop = M.build(JSON.stringify({ menu: { apps: { K: { label: "Loop", open: "root" } } } }))
assert(indexIn(en, loop.menu).length < 60)
// Names every object already has are refused, as a layer and as a target.
for (const name of ["__proto__", "constructor", "toString"]) {
  const bad = M.build(`{"menu":{"${name}":{"K":{"label":"x","run":["y"]}},"root":{"J":{"open":"${name}"}}}}`)
  assert.equal(bad.problems.length, 2, name)
  assert.equal(bad.menu.root.J, undefined)
  assert.equal(vm.runInContext("({}).K", M), undefined)
}

// An oversized file is not parsed; the defaults stay.
const huge = M.build(`{"menu":{"root":{"K":null}}}${" ".repeat(M.MAX_FILE)}`)
assert.equal(huge.problems.length, 1)
assert(huge.menu.root.K)
console.log("ok")
