const test = require('node:test');
const assert = require('node:assert/strict');
const vm = require('node:vm');
const source = require('node:fs').readFileSync(require.resolve('../sw.js'), 'utf8');

const home = 'https://example.org/';
function request(status, saved) {
  const handlers = {};
  const cache = {
    match: async key => key === home && saved ? new Response(saved) : undefined,
    put: async (key, response) => { if (key === home) saved = await response.text(); }
  };
  vm.runInNewContext(source, {
    URL, Response,
    self: {registration: {scope: home}, addEventListener: (name, fn) => handlers[name] = fn},
    caches: {open: async () => cache},
    fetch: async () => {
      if (!status) throw Error('Offline');
      return new Response('network', {status});
    }
  });
  let result;
  handlers.fetch({request: new Request(home+'index.html?v=3'), respondWith: p => result = p});
  return result;
}
for (const [status, cached, expected, body] of [
  [503, 'saved', 200, 'saved'], [503, null, 503, 'network'],
  [404, 'saved', 200, 'saved'], [200, 'saved', 200, 'network'],
  [0, 'saved', 200, 'saved'], [0, null, 0, '']
]) {
  test('status '+status+' with '+(cached || 'empty')+' cache', async () => {
    const res = await request(status, cached);
    assert.equal(res.status, expected);
    assert.equal(await res.text(), body);
  });
}
