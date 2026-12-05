const CACHE_NAME="chelenqo-exam-shell-v2";
const APP_SHELL=["./","./index.html","./registration.html","./manifest.webmanifest"];
const APP_SHELL_PATHS=new Set(["/","/index.html","/registration.html","/manifest.webmanifest"]);
self.addEventListener("install",event=>{
  event.waitUntil((async()=>{
    const cache=await caches.open(CACHE_NAME);
    await Promise.all(APP_SHELL.map(path=>cache.add(path).catch(error=>{
      console.warn("CHELENQO: optional app-shell resource was not cached:",path,error);
    })));
    if(!await cache.match("./index.html"))throw new Error("CHELENQO app shell could not cache index.html.");
    await self.skipWaiting();
  })());
});
self.addEventListener("activate",event=>{
  event.waitUntil(caches.keys().then(keys=>Promise.all(
    keys.filter(key=>key.startsWith("chelenqo-exam-shell-")&&key!==CACHE_NAME).map(key=>caches.delete(key))
  )).then(()=>self.clients.claim()));
});
self.addEventListener("fetch",event=>{
  const request=event.request;
  if(request.method!=="GET")return;
  const url=new URL(request.url);
  if(url.origin!==self.location.origin||!APP_SHELL_PATHS.has(url.pathname))return;
  event.respondWith((async()=>{
    const cache=await caches.open(CACHE_NAME);
    const cached=await cache.match(request,{ignoreSearch:true})||await cache.match("./index.html");
    if(cached)return cached;
    return fetch(request);
  })());
});
