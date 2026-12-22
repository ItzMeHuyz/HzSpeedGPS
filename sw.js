/* HzSpeedo – service worker: chạy offline */
const APP='hzspeedo-app-v1', TILES='hzspeedo-tiles-v1', MAX_TILES=900;
const SCOPE=self.registration.scope;

self.addEventListener('install',e=>{
  self.skipWaiting();
  e.waitUntil(caches.open(APP).then(c=>Promise.all(
    [SCOPE,SCOPE+'index.html'].map(u=>c.add(new Request(u,{cache:'reload'})).catch(()=>{}))
  )));
});

self.addEventListener('activate',e=>{
  e.waitUntil(caches.keys()
    .then(ks=>Promise.all(ks.filter(k=>k!==APP&&k!==TILES).map(k=>caches.delete(k))))
    .then(()=>self.clients.claim()));
});

self.addEventListener('fetch',e=>{
  const r=e.request;
  if(r.method!=='GET')return;
  const u=new URL(r.url);
  if(u.origin===location.origin){ e.respondWith(appFetch(r)); return; }
  if(/(^|\.)google\.com$/.test(u.hostname)&&u.pathname.indexOf('/vt')===0 || /(^|\.)tile\.openstreetmap\.org$/.test(u.hostname)){
    e.respondWith(tileFetch(r));
  }
});

// Ưu tiên mạng (để nhận bản mới), quá 3,5 giây hoặc mất mạng thì dùng bản đã lưu
async function appFetch(r){
  const c=await caches.open(APP);
  try{
    const res=await Promise.race([fetch(r),new Promise((_,j)=>setTimeout(j,3500))]);
    if(res&&res.ok){
      c.put(r,res.clone());
      if(r.mode==='navigate')c.put(SCOPE+'index.html',res.clone());
    }
    return res;
  }catch(_){
    return (await c.match(r,{ignoreSearch:true}))
        || (await c.match(SCOPE+'index.html'))
        || (await c.match(SCOPE))
        || Response.error();
  }
}

// Ô bản đồ: có trong bộ nhớ thì dùng ngay, đồng thời làm mới khi có mạng
async function tileFetch(r){
  const c=await caches.open(TILES);
  const hit=await c.match(r);
  const net=fetch(r).then(res=>{
    if(res&&(res.ok||res.type==='opaque')){
      c.put(r,res.clone());
      if(Math.random()<.03)trim(c);
    }
    return res;
  }).catch(()=>null);
  return hit||(await net)||Response.error();
}
async function trim(c){
  const ks=await c.keys();
  if(ks.length>MAX_TILES)await Promise.all(ks.slice(0,ks.length-MAX_TILES+100).map(k=>c.delete(k)));
}
