(() => {
  'use strict';
  const key = 'BLBhEqXsl7HL6meWYXFalvrMla43IioIw4-VcfcaDppxfLFxaZXzZ7i8U08j6nagdHsqB8MVg7H0VjCCUWvr7vg';
  let messaging, ready, stage = "initialisation";
  function script(src) {
    return new Promise((resolve,reject) => {
      const s=document.createElement('script'); s.src=src;
      s.onload=resolve; s.onerror=()=>reject(new Error('Chargement impossible : '+src));
      document.head.appendChild(s);
    });
  }
  async function setup() {
    if (!window.isSecureContext || !('serviceWorker' in navigator) || !('PushManager' in window) || !('Notification' in window)) {
      throw new Error('Web Push indisponible. Sur iPhone, ouvre BEVIES depuis son icône installée.');
    }
    stage='configuration Firebase';
    await script('/bevies-firebase-config.js');
    if(!window.BEVIES_FIREBASE_CONFIG?.appId) throw new Error('Configuration Firebase absente');
    stage='chargement SDK Firebase';
    // Use a separate named app, without touching Flutter authentication.
    if (!window.firebase?.initializeApp) await script('https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js');
    if (!window.firebase?.messaging) await script('https://www.gstatic.com/firebasejs/10.7.0/firebase-messaging-compat.js');
    stage='compatibilité navigateur';
    if (!await firebase.messaging.isSupported()) throw new Error('Firebase Messaging non compatible avec ce navigateur.');
    const app = firebase.apps.find(a=>a.name==='bevies-push') || firebase.initializeApp(window.BEVIES_FIREBASE_CONFIG,'bevies-push');
    messaging=app.messaging();
    messaging.onMessage(p=>window.postMessage('BEVIES_PUSH_0162:'+JSON.stringify({title:p.notification?.title||p.data?.title||'Notification BEVIES',body:p.notification?.body||p.data?.body||''}),location.origin));
    stage='service worker';
    const registration=await navigator.serviceWorker.register('/firebase-messaging-sw.js',{scope:'/firebase-cloud-messaging-push-scope'});
    // navigator.serviceWorker.ready would wait for a worker controlling the page,
    // but FCM uses a dedicated scope. Wait on this registration instead.
    for(let i=0;i<150&&!registration.active;i++) await new Promise(r=>setTimeout(r,200));
    if(!registration.active) throw new Error('Service worker non actif après 30 secondes.');
    return registration;
  }
  function prepare(){ if(!ready) ready=setup().catch(e=>{ready=null;throw e;}); return ready; }
  window.beviesPush0162={
    prepare:()=>prepare().then(()=>true),
    enable:async()=>{
      try {
      stage="autorisation iPhone";
      if(!('Notification' in window)) throw new Error('Notifications non disponibles sur cet appareil.');
      // Call synchronously within the user's tap, before any network await.
      const permission=Notification.permission==='granted'?'granted':await Notification.requestPermission();
      if(permission!=='granted') throw new Error('Autorisation non accordée. Vérifie les réglages de notifications.');
      const registration=await prepare();
      stage="récupération du jeton FCM";
      const token=await messaging.getToken({vapidKey:key,serviceWorkerRegistration:registration});
      if(!token) throw new Error('Jeton Firebase indisponible.');
      return JSON.stringify({ok:true,token});
      } catch(e) { return JSON.stringify({ok:false,error:stage+" : "+(e?.code ? e.code+" — " : "")+(e?.message || String(e))}); }
    },
    disable:async()=>{try {await prepare();await messaging.deleteToken();return JSON.stringify({ok:true});} catch(e){return JSON.stringify({ok:false,error:e?.message||String(e)});}}
  };
})();
