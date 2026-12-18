// The export step supplies assets and version. Use the registration path
// to keep separate games on the same GitHub Pages origin independent.
const scope = self.registration.scope;
const prefix = 'fast-cars:' + scope + ':';
const key = prefix + version;
const urls = assets.map(file => new URL(file, scope).href);

self.addEventListener('install', event => {
    event.waitUntil(caches.open(key).then(cache =>
        cache.addAll(urls.map(url => new Request(url, {cache: 'reload'})))
    ));
});

self.addEventListener('activate', event => {
    event.waitUntil((async () => {
        for (const old of await caches.keys()) {
            if (old.startsWith(prefix) && old !== key) await caches.delete(old);
        }
        await self.clients.claim();
    })());
});

self.addEventListener('fetch', event => {
    if (event.request.method !== 'GET') return;
    const url = new URL(event.request.url);
    url.search = '';
    if (url.href === scope) url.pathname += 'index.html';
    if (!urls.includes(url.href)) return;
    event.respondWith((async () => {
        const cache = await caches.open(key);
        return (await cache.match(url.href)) || fetch(event.request);
    })());
});
