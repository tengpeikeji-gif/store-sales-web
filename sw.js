// 桌面版用。只负责：没网时给一句提示。不保存页面、账号和营业数据。
self.addEventListener('install',()=>self.skipWaiting());
self.addEventListener('activate',e=>e.waitUntil(self.clients.claim()));
self.addEventListener('fetch',e=>{
 if(e.request.mode!=='navigate')return;
 e.respondWith(fetch(e.request).catch(()=>new Response('<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width"><body style="background:#0d1714;color:#e7f1ed;font:18px system-ui;text-align:center;padding-top:30vh">没有连上网络<br><br><button style="font-size:18px;padding:12px 24px" onclick="location.reload()">再试一次</button>',{headers:{'Content-Type':'text/html; charset=utf-8'}})));
});
