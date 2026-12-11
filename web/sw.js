const CACHE='pulso-tienda-e3-static-v1';
const FILES=['./','./index.html','./styles.css','./app.mjs','./incident-model.mjs','./firebase-config.js','./manifest.json','./icon-192.png','./icon-512.png'];
self.addEventListener('install',event=>event.waitUntil(caches.open(CACHE).then(cache=>cache.addAll(FILES))));
self.addEventListener('activate',event=>event.waitUntil(self.clients.claim()));
self.addEventListener('fetch',event=>{
 const url=new URL(event.request.url);
 if(url.origin!==self.location.origin || event.request.method!=='GET')return;
 event.respondWith(caches.match(event.request).then(hit=>hit||fetch(event.request)));
});
