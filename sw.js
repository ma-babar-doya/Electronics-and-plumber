self.addEventListener('install',function(){self.skipWaiting()});
self.addEventListener('fetch',function(e){var r=e.request;if(r.method!=='GET'||new URL(r.url).origin!==location.origin)return;
e.respondWith(fetch(r).then(function(x){if(x.ok){var c=x.clone();caches.open('v1').then(function(k){k.put(r,c)})}return x}).catch(function(){return caches.match(r).then(function(m){return m||Response.error()})}))});
