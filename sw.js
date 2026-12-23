/* HzSpeedo – service worker v2: chạy offline */
const APP='hzspeedo-app-v2', TILES='hzspeedo-tiles-v1', MAX_TILES=900;
const SCOPE=self.registration.scope, INDEX=SCOPE+'index.html';

// Safari từ chối dùng response "đã chuyển hướng" làm trang → luôn lưu bản sạch
async function clean(res){
  if(!res||!res.redirected)return res;
  const body=await res.clone().blob();
  return new Response(body,{status:res.status,statusText:res.statusText,headers:res.headers});
}

async function precache(){
  const c=await caches.open(APP);
  for(const u of [SCOPE,INDEX]){
    try{
      const res=await fetch(new Request(u,{cache:'reload'}));
      if(res&&res.ok){
        const cl=await clean(res);
        await c.put(INDEX,cl.clone());
        await c.put(SCOPE,cl);
        return true;
      }
    }catch(_){}
  }
  return false;
}

self.addEventListener('install',e=>{
  self.skipWaiting();
  e.waitUntil(precache().then(ok=>{ if(!ok) throw new Error('precache failed'); }));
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
  if(r.mode==='navigate'&&u.origin===location.origin){ e.respondWith(navFetch(e)); return; }
  if(u.origin===location.origin){ e.respondWith(sameFetch(r)); return; }
  if((/(^|\.)google\.com$/.test(u.hostname)&&u.pathname.indexOf('/vt')===0)||/(^|\.)tile\.openstreetmap\.org$/.test(u.hostname)){
    e.respondWith(tileFetch(r));
  }
});

// Mở trang: có mạng thì lấy bản mới (tối đa chờ 1,5 giây), không thì mở ngay bản đã lưu
async function navFetch(e){
  const c=await caches.open(APP);
  const net=fetch(e.request).then(async res=>{
    if(res.type==='opaqueredirect')return res;
    if(res.ok){
      const cl=await clean(res);
      await c.put(INDEX,cl.clone());
      await c.put(SCOPE,cl.clone());
    }
    return res;
  });
  e.waitUntil(net.catch(()=>{}));
  let res=null;
  try{ res=await Promise.race([net,new Promise((_,j)=>setTimeout(j,1500))]); }catch(_){}
  if(res&&(res.ok||res.type==='opaqueredirect'))return res;
  return (await c.match(INDEX))||(await c.match(SCOPE))||res||Response.error();
}

async function sameFetch(r){
  const c=await caches.open(APP);
  try{
    const res=await fetch(r);
    if(res.ok&&res.type==='basic')c.put(r,res.clone());
    return res;
  }catch(_){
    return (await c.match(r,{ignoreSearch:true}))||Response.error();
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
