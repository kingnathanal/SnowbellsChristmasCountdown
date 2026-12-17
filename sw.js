// Keep the last successful page available when the network drops.
const version = 'snowbells-1';
const home = new URL('./', self.registration.scope).href;
const files = [home, 'icon.png', 'icon512.png', 'manifest.webmanifest']
  .map(path => new URL(path,home).href);
self.addEventListener('install', event => event.waitUntil(
  caches.open(version).then(cache => cache.addAll(files))
));
self.addEventListener('activate', event => event.waitUntil((async () => {
  for (const name of await caches.keys()) {
    if (name.startsWith('snowbells-') && name !== version) await caches.delete(name);
  }
  await self.clients.claim();
})()));
self.addEventListener('fetch', event => {
  const req = event.request;
  const url = new URL(req.url);
  url.search = url.hash = '';
  const key = url.href === home+'index.html' ? home : url.href;
  if (req.method !== 'GET' || !files.includes(key)) return;
  event.respondWith((async () => {
    const cache = await caches.open(version);
    try {
      const response = await fetch(req);
      if (!response.ok) return (await cache.match(key)) || response;
      if (!response.redirected) {
        try { await cache.put(key, response.clone()); } catch {}
      }
      return response;
    } catch {
      return await cache.match(key) || Response.error();
    }
  })());
});
