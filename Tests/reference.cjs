// Portable reference model only. The macOS job tests the Objective-C implementation.
const split = s => Array.from(new Intl.Segmenter('ko').segment(s), x => x.segment);
const cases = require('./edits.json');
for (const [before, after, deletes, suffix] of cases) {
  const a = split(before), b = split(after);
  let n = 0;
  while (n < a.length && a[n] === b[n]) n++;
  require('node:assert/strict').deepEqual([a.length - n, b.slice(n).join('')], [deletes, suffix]);
}
console.log(cases.length, 'reference cases passed');
