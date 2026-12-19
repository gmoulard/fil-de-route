// Outils communs : serveur statique de l'application construite, navigateur,
// accessibilité Flutter activée pour retrouver les boutons par leur texte.
'use strict';
const http = require('http');
const fs = require('fs');
const path = require('path');
const { chromium } = require('playwright');

const RACINE = path.resolve(__dirname, '../../app/build/web');
const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.json': 'application/json', '.wasm': 'application/wasm', '.png': 'image/png', '.otf': 'font/otf', '.ttf': 'font/ttf' };

function servir(port = 8099) {
  const s = http.createServer((req, res) => {
    let f = path.join(RACINE, decodeURIComponent(req.url.split('?')[0]));
    if (!f.startsWith(RACINE) || !fs.existsSync(f) || fs.statSync(f).isDirectory()) f = path.join(RACINE, 'index.html');
    res.writeHead(200, { 'content-type': TYPES[path.extname(f)] ?? 'application/octet-stream' });
    fs.createReadStream(f).pipe(res);
  });
  return new Promise((ok) => s.listen(port, () => ok(s)));
}

async function ouvrir(browser, { langue = 'fr', position = { latitude: 47.48, longitude: -3.12 }, horloge, stockage } = {}) {
  const ctx = await browser.newContext({
    locale: langue, viewport: { width: 390, height: 844 }, deviceScaleFactor: 2,
    permissions: ['geolocation'], geolocation: position, timezoneId: 'Europe/Paris',
  });
  if (stockage) await ctx.addInitScript((s) => { for (const [k, v] of Object.entries(s)) if (!localStorage.getItem(k)) localStorage.setItem(k, JSON.stringify(v)); }, stockage);
  // GPS simulé : Chromium se bloque quand l'application l'interroge en
  // rafale ; la position vient de window.__position, avec l'heure de la page
  // (celle de l'horloge simulée, s'il y en a une).
  await ctx.addInitScript((p) => {
    window.__position = p;
    const lire = () => ({ coords: { latitude: window.__position.latitude, longitude: window.__position.longitude, accuracy: 5, altitude: null, altitudeAccuracy: null, heading: null, speed: 0 }, timestamp: Date.now() });
    const g = navigator.geolocation;
    g.getCurrentPosition = (ok) => setTimeout(() => ok(lire()), 0);
    let n = 0;
    const suivis = {};
    g.watchPosition = (ok) => { const id = ++n; suivis[id] = setInterval(() => ok(lire()), 1000); return id; };
    g.clearWatch = (id) => { clearInterval(suivis[id]); delete suivis[id]; };
  }, position);
  // Heure de la page décalable par avancer() : seul Date change ; les minuteries
  // et les animations restent en temps réel (l'horloge simulée de Playwright
  // laissait des boîtes de dialogue figées à l'écran).
  await ctx.addInitScript(() => {
    const Reelle = Date;
    let decalage = 0;
    window.__avancer = (ms) => { decalage += ms; };
    class Decalee extends Reelle {
      constructor(...a) { if (a.length) super(...a); else super(Reelle.now() + decalage); }
      static now() { return Reelle.now() + decalage; }
    }
    window.Date = Decalee;
  });
  const page = await ctx.newPage();
  page.on('pageerror', (e) => console.log('  [erreur page]', e.message));
  return { ctx, page };
}

async function charger(page, serveurPort = 8099) {
  await page.goto(`http://localhost:${serveurPort}/`);
  await page.waitForSelector('flt-semantics-placeholder', { state: 'attached', timeout: 60000 });
  await pause(page, 3000);
  await page.evaluate(() => document.querySelector('flt-semantics-placeholder').click());
  await page.waitForSelector('flt-semantics', { state: 'attached', timeout: 30000 });
  await pause(page, 800);
}

const pause = (page, ms) => page.waitForTimeout(ms);

// Texte lisible par l'accessibilité : sert aux scénarios (clics par libellé).
async function libelles(page) {
  return page.evaluate(() => [...document.querySelectorAll('flt-semantics')].filter((e) => e.getAttribute('role') || !e.querySelector('flt-semantics')).map((e) => `${e.getAttribute('role') || '-'}: ${(e.getAttribute('aria-label') || e.textContent || '').trim().slice(0, 60)}`));
}

// Clic au centre de l'élément accessible (sans enfant accessible) dont le
// libellé ou le texte est `texte` (chaîne : texte exact d'abord, puis
// contenant ; ou expression régulière). Le dernier trouvé est touché : une
// boîte de dialogue vient après l'écran qu'elle recouvre.
async function toucher(page, texte, { attente = 600, delai = 15000 } = {}) {
  const motif = texte instanceof RegExp ? { source: texte.source, flags: texte.flags } : { exact: texte };
  const fin = Date.now() + delai;
  for (;;) {
    const c = await page.evaluate((m) => {
      const tous = [...document.querySelectorAll('flt-semantics')].filter((e) => !e.querySelector('flt-semantics'));
      const lib = (e) => (e.getAttribute('aria-label') || e.textContent || '').trim();
      let l;
      if (m.source) l = tous.filter((e) => new RegExp(m.source, m.flags).test(lib(e)));
      else {
        l = tous.filter((e) => lib(e) === m.exact);
        if (!l.length) l = tous.filter((e) => lib(e).includes(m.exact));
      }
      const e = l[l.length - 1];
      if (!e) return null;
      e.scrollIntoView({ block: 'center' });
      const r = e.getBoundingClientRect();
      return { x: r.x + r.width / 2, y: r.y + r.height / 2 };
    }, motif);
    if (c) { await pause(page, 300); await page.mouse.click(c.x, c.y); await pause(page, attente); return; }
    if (Date.now() > fin) throw new Error(`introuvable : ${texte}`);
    await pause(page, 300);
  }
}

// Fait défiler jusqu'à l'élément dont le libellé commence par `texte`.
async function montrer(page, texte) {
  await page.evaluate((t) => {
    const e = [...document.querySelectorAll('flt-semantics')].find((x) => (x.getAttribute('aria-label') || x.textContent || '').trim().startsWith(t));
    e?.scrollIntoView({ block: 'start' });
  }, texte);
  await pause(page, 800);
}

async function photo(page, fichier) {
  fs.mkdirSync(path.dirname(fichier), { recursive: true });
  await page.screenshot({ path: fichier });
  console.log('  capture', path.relative(process.cwd(), fichier));
}

// Avance l'heure de la page (ms) ; le prochain contrôle de l'application
// (toutes les minutes) en tient compte.
const avancer = (page, ms) => page.evaluate((m) => window.__avancer(m), ms);

// Déplace le téléphone simulé.
const deplacer = (page, latitude, longitude) => page.evaluate((p) => { window.__position = p; }, { latitude, longitude });

module.exports = { avancer, deplacer, montrer, servir, ouvrir, charger, libelles, toucher, photo, pause, chromium };
