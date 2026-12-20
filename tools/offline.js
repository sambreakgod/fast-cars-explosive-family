// The export step supplies assets and version. Use the registration path
// to keep separate games on the same GitHub Pages origin independent.
const scope = self.registration.scope;
const prefix = 'fast-cars:' + scope + ':';
const key = prefix + version;
const engineKey = prefix + 'engine:' + engineId;
const wasm = new URL('index.wasm', scope).href;
const urls = assets.map(file => new URL(file, scope).href);

self.addEventListener('install', event => {
    // Keep the large runtime across content-only updates on this scope.
    event.waitUntil((async () => {
        const engine = await caches.open(engineKey);
        const cache = await caches.open(key);
        const requests = urls.filter(url => url !== wasm)
            .map(url => new Request(url, {cache: 'reload'}));
        await Promise.all([
            cache.addAll(requests),
            engine.match(wasm).then(hit => hit || engine.add(new Request(wasm, {cache: 'reload'})))
        ]);
    })());
});

self.addEventListener('activate', event => {
    event.waitUntil((async () => {
        for (const old of await caches.keys()) {
            if (old.startsWith(prefix) && old !== key && old !== engineKey) await caches.delete(old);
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
        const cache = await caches.open(url.href === wasm ? engineKey : key);
        return (await cache.match(url.href)) || fetch(event.request);
    })());
});
