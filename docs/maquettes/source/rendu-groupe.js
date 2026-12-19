// Exporte les écrans de ecrans-groupe.html (un élément .ecran par écran, id = nom du PNG) : node rendu-sos.js <dossier des PNG>
const {chromium}=require('playwright');const path=require('path');
(async()=>{const b=await chromium.launch();
const p=await b.newPage({viewport:{width:390,height:844},deviceScaleFactor:1.5});
await p.goto('file://'+path.resolve(__dirname,'ecrans-groupe.html'));
for(const e of await p.$$('.ecran')){const id=await e.getAttribute('id');await e.screenshot({path:path.join(process.argv[2],id+'.png')});}
await b.close()})();
