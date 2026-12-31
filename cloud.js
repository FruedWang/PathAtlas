"use strict";
const cloud=(()=> {
  const cfg=window.PATHATLAS_CONFIG||{},base=String(cfg.url||"").replace(/\/$/,""),key=String(cfg.publishableKey||"");
  const configured=/^https:\/\/[a-z0-9-]+\.supabase\.co$/i.test(base)&&!!key&&!key.startsWith("sb_secret_");
  // Supabase legacy anon JWTs are accepted, never service_role credentials.
  let safe=configured;
  if(key.split(".").length===3){try{safe=safe&&JSON.parse(atob(key.split(".")[1].replace(/-/g,"+").replace(/_/g,"/"))).role==="anon"}catch{safe=false}}
  else safe=safe&&key.startsWith("sb_publishable_");
  let session=null,refreshing=null;
  const sk="pathatlas.auth.session.v2";
  try{session=JSON.parse(sessionStorage.getItem(sk)||"null")}catch{}
  function store(s){session=s;try{s?sessionStorage.setItem(sk,JSON.stringify(s)):sessionStorage.removeItem(sk)}catch{}}
  async function request(path,{method="GET",body,token,prefer}={}){
    if(!safe)throw Error("尚未配置数据库");
    const h={apikey:key,"Content-Type":"application/json"};if(token)h.Authorization="Bearer "+token;if(prefer)h.Prefer=prefer;
    const res=await fetch(base+path,{method,headers:h,body:body===undefined?undefined:JSON.stringify(body),cache:"no-store"});
    const raw=await res.text();let v;try{v=raw?JSON.parse(raw):null}catch{v=null}
    if(!res.ok)throw Error(v?.msg||v?.message||v?.error_description||"请求失败 ("+res.status+")");return v
  }
  function takeSession(s){if(!s?.access_token||!s?.refresh_token)throw Error("登录凭证无效");store({...s,expires_at:s.expires_at||Math.floor(Date.now()/1000)+(s.expires_in||3600)})}
  async function token(){if(!session)throw Error("请先登录");if(session.expires_at>Math.floor(Date.now()/1000)+45)return session.access_token;
    if(!refreshing)refreshing=request("/auth/v1/token?grant_type=refresh_token",{method:"POST",body:{refresh_token:session.refresh_token}}).then(takeSession).catch(e=>{store(null);throw e}).finally(()=>refreshing=null);
    await refreshing;return session.access_token}
  async function api(path,opts={}){return request("/rest/v1/"+path,{...opts,token:await token()})}
  return {configured:safe,get session(){return session},api,async user(){return request("/auth/v1/user",{token:await token()})},
    async login(email,password){takeSession(await request("/auth/v1/token?grant_type=password",{method:"POST",body:{email,password}}))},
    async signup(email,password){await request("/auth/v1/signup?redirect_to="+encodeURIComponent(new URL("./",location.href).href),{method:"POST",body:{email,password}})},
    async signout(){try{if(session)await request("/auth/v1/logout",{method:"POST",token:await token()})}finally{store(null)}},
    async acceptCallback(){const p=new URLSearchParams(location.hash.slice(1));if(!p.has("access_token"))return;const s={access_token:p.get("access_token"),refresh_token:p.get("refresh_token"),expires_in:Number(p.get("expires_in"))||3600};history.replaceState(null,"",location.pathname);takeSession(s)}
  };
})();
