// Rendu minimal des .dc.html (holes, sc-for, sc-if, renderVals) pour exporter les maquettes en PNG.
const {chromium}=require('playwright');const fs=require('fs');const path=require('path');
const [dir,out]=process.argv.slice(2);
(async()=>{const b=await chromium.launch();
for(const f of fs.readdirSync(dir).filter(f=>f.endsWith('.dc.html'))){
  let h=fs.readFileSync(path.join(dir,f),'utf8');
  const js=h.match(/<script type="text\/x-dc"[^>]*>([\s\S]*?)<\/script>/)[1];
  const props=JSON.parse(h.match(/data-props='([^']*)'/)[1].replace(/&#39;/g,"'").replace(/&amp;/g,'&'));
  const {width:w,height:hh}=props.$preview;
  const tpl=h.match(/<x-dc>([\s\S]*)<\/x-dc>/)[1];
  const helmet=(tpl.match(/<helmet>([\s\S]*?)<\/helmet>/)||['',''])[1];
  const body=tpl.replace(/<helmet>[\s\S]*?<\/helmet>/,'');
  const p=await b.newPage({viewport:{width:w,height:hh},deviceScaleFactor:1.5});
  await p.setContent(`<!doctype html><html><head><meta charset="utf-8">${helmet}</head><body><template id="t">${body}</template><div id="r"></div></body></html>`,{waitUntil:'networkidle'});
  await p.evaluate(({js})=>{
    class DCLogic{constructor(){this.props={};this.state={}}setState(s){Object.assign(this.state,s)}forceUpdate(){}}
    const C=new Function('DCLogic',js+';return Component')(DCLogic); const c=new C(); if(c.state===undefined)c.state={};
    const V=c.renderVals();
    const get=(sc,p)=>{p=p.trim(); if(p==='true')return true; if(p==='false')return false; if(/^-?\d+(\.\d+)?$/.test(p))return +p;
      return p.split('.').reduce((o,k)=>o==null?o:o[k],sc)};
    const interp=(s,sc)=>s.replace(/\{\{([^}]+)\}\}/g,(_,k)=>{const v=get(sc,k);return v==null?'':v});
    function walk(n,sc){
      for(const ch of [...n.childNodes]){
        if(ch.nodeType===3){ if(ch.textContent.includes('{{')) ch.textContent=interp(ch.textContent,sc); continue;}
        if(ch.nodeType!==1) continue;
        const t=ch.tagName.toLowerCase();
        if(t==='sc-if'){const m=ch.getAttribute('value').match(/\{\{([^}]+)\}\}/);const v=get(sc,m[1]);
          if(v){walk(ch,sc);ch.replaceWith(...ch.childNodes)}else ch.remove(); continue;}
        if(t==='sc-for'){const m=ch.getAttribute('list').match(/\{\{([^}]+)\}\}/);const L=get(sc,m[1])||[];const as=ch.getAttribute('as');
          const frag=document.createDocumentFragment();
          L.forEach((it,i)=>{const c2=ch.cloneNode(true);walk(c2,{...sc,[as]:it,$index:i});frag.append(...c2.childNodes)});
          ch.replaceWith(frag); continue;}
        for(const a of [...ch.attributes]){ if(a.value.includes('{{')){
          const whole=a.value.match(/^\{\{([^}]+)\}\}$/);
          if(/^on[A-Z]/.test(a.name)){ch.removeAttribute(a.name);continue}
          const v=whole?get(sc,whole[1]):interp(a.value,sc);
          if(a.name==='checked'){ch.removeAttribute('checked'); if(v) ch.setAttribute('checked','');}
          else if(v===false||v==null) ch.removeAttribute(a.name); else ch.setAttribute(a.name,v===true?'':v);
        } else if(/^on[A-Z]/.test(a.name)) ch.removeAttribute(a.name);}
        walk(ch,sc);
      }}
    const r=document.getElementById('r'); r.append(document.getElementById('t').content.cloneNode(true)); walk(r,V);
  },{js});
  await p.evaluate(()=>document.fonts.ready);
  await p.screenshot({path:path.join(out,f.replace('.dc.html','.png').toLowerCase()),clip:{x:0,y:0,width:w,height:hh}});
  await p.close();
}
await b.close()})();
