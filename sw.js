// Service worker de Menú familiar: guarda la app para abrirla sin conexión.
// Estrategia: se sirve lo guardado al instante y se actualiza en segundo plano
// (la versión nueva se ve la siguiente vez que abras la app).
const CACHE='menu-familiar-v1';
const LOCAL=['./','index.html','supabase.js','manifest.webmanifest','icono-192.png','icono-512.png','icono-180.png'];
self.addEventListener('install',e=>{
  e.waitUntil(caches.open(CACHE).then(async c=>{
    await Promise.all(LOCAL.map(u=>c.add(u).catch(()=>{})));
  }).then(()=>self.skipWaiting()));
});
self.addEventListener('activate',e=>{
  e.waitUntil(caches.keys().then(ks=>Promise.all(ks.filter(k=>k!==CACHE).map(k=>caches.delete(k)))).then(()=>self.clients.claim()));
});
self.addEventListener('fetch',e=>{
  const r=e.request;
  if(r.method!=='GET')return;
  const u=new URL(r.url);
  const propio=u.origin===location.origin;
  if(!propio)return; // Supabase y demás servicios: siempre a la red
  e.respondWith(caches.open(CACHE).then(async c=>{
    const guardado=await c.match(r,{ignoreSearch:propio});
    const red=fetch(r).then(resp=>{if(resp&&resp.ok)c.put(r,resp.clone());return resp}).catch(()=>null);
    if(guardado){e.waitUntil(red);return guardado}
    const resp=await red;
    return resp||(r.mode==='navigate'?c.match('index.html'):Response.error());
  }));
});
