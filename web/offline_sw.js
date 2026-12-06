// Offline cache for the Globsi web app (ROADMAP stage 16).
//
// Files whose name carries a content hash (built with --web-content-hash)
// never change, so they are served from the cache once fetched. The entry
// files (index.html, flutter_bootstrap.js, manifest.json, version.json) and
// the unhashed CanvasKit files are fetched from the network first so a new
// deploy is picked up, with the cache as the offline fallback.
'use strict';

const CACHE = 'globsi-v1';

self.addEventListener('install', (event) => {
  self.skipWaiting();
  event.waitUntil(
    caches.open(CACHE).then((cache) =>
      cache.addAll(['./', 'flutter_bootstrap.js', 'manifest.json'])),
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    for (const key of await caches.keys()) {
      if (key !== CACHE) await caches.delete(key);
    }
    await self.clients.claim();
  })());
});

// "main.dart.300dbe11.js", "flags/tr.1a2b3c4d.svg", ...
const hashed = /\.[0-9a-f]{8}(\.[a-z0-9]+)?$/;

self.addEventListener('fetch', (event) => {
  const request = event.request;
  if (request.method !== 'GET') return;
  const url = new URL(request.url);
  if (url.origin !== self.location.origin) return;
  event.respondWith(hashed.test(url.pathname)
      ? cacheFirst(request)
      : networkFirst(request));
});

async function cacheFirst(request) {
  const cached = await caches.match(request);
  if (cached) return cached;
  const response = await fetch(request);
  if (response.ok) {
    const cache = await caches.open(CACHE);
    await cache.put(request, response.clone());
  }
  return response;
}

async function networkFirst(request) {
  try {
    const response = await fetch(request);
    if (response.ok) {
      const cache = await caches.open(CACHE);
      await cache.put(request, response.clone());
    }
    return response;
  } catch (error) {
    const cached = await caches.match(request, { ignoreSearch: true });
    if (cached) return cached;
    throw error;
  }
}
