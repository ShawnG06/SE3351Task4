// Exercise the companion's actual rendering and filtering with a DOM stand-in.
// This is a logic test, not a browser/accessibility test.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');
const path = require('node:path');

function element(tag) {
  return {
    tag, children: [], value: '', style: {}, events: {},
    append(child) { this.children.push(child); },
    replaceChildren() { this.children = []; },
    addEventListener(name, callback) { this.events[name] = callback; },
  };
}
const elements = Object.fromEntries(['search', 'building', 'stops', 'count'].map(id => [id, element(id)]));
const document = {
  querySelector(selector) { return elements[selector.slice(1)]; },
  createElement: element,
};
const context = vm.createContext({ window: {}, document });
for (const file of ['data.js', 'script.js']) {
  vm.runInContext(fs.readFileSync(path.join(__dirname, '..', 'companion', file), 'utf8'), context);
}
assert.equal(elements.stops.children.length, 12);
assert.equal(elements.stops.children.flatMap(card => card.children).filter(el => el.tag === 'a').length, 4);
elements.building.value = 'SEB';
elements.building.events.change();
assert.equal(elements.stops.children.length, 4);
elements.search.value = 'P07';
elements.search.events.input();
assert.equal(elements.stops.children.length, 1);
assert.match(elements.stops.children[0].children.find(el => el.tag === 'h2').textContent, /Career Services/);
elements.search.value = 'no such stop';
elements.search.events.input();
assert.equal(elements.count.textContent, '0 destinations');
console.log('PASS: companion rendering and search/filter logic (12, 4, 1, 0 destinations; DOM stand-in)');
