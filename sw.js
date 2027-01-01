const CACHE = "rueckenfit-v35";
const ASSETS = [
  ".",
  "index.html",
  "manifest.webmanifest",
  "vendor/d3.v7.min.js",
  "icons/icon-192.png",
  "icons/icon-512.png",
  "icons/apple-touch-icon.png",
  "figur/muede.webp",
  "figur/winken.webp",
  "figur/flex.webp",
  "figur/flex_max.webp",
  "figur/bf_wave.webp",
  "figur/bf_yawn.webp",
  "figur/bf_squat.webp",
  "figur/bf_pushup.webp",
  "figur/bf_flex.webp",
  "figur/bf_cheer.webp",
];

self.addEventListener("install", (e) => {
  e.waitUntil(caches.open(CACHE).then((c) => c.addAll(ASSETS)));
  self.skipWaiting();
});

self.addEventListener("activate", (e) => {
  e.waitUntil(
    caches.keys().then((keys) =>
      Promise.all(keys.filter((k) => k !== CACHE).map((k) => caches.delete(k)))
    )
  );
  self.clients.claim();
});

// Netz zuerst, bei Offline aus dem Cache
self.addEventListener("fetch", (e) => {
  if (e.request.method !== "GET") return;
  e.respondWith(
    fetch(e.request)
      .then((res) => {
        const copy = res.clone();
        caches.open(CACHE).then((c) => c.put(e.request, copy));
        return res;
      })
      .catch(() => caches.match(e.request).then((m) => m || caches.match("index.html")))
  );
});
