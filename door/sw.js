self.addEventListener("install", e => e.waitUntil((async () => {
  for (const k of await caches.keys()) await caches.delete(k);
  self.registration.unregister();
  throw new Error("no worker");
})()));
