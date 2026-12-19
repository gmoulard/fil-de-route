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
  const page = await ctx.newPage();
  page.on('pageerror', (e) => console.log('  [erreur page]', e.message));
  if (horloge) await page.clock.install({ time: horloge });
  return { ctx, page };
}

async function charger(page, serveurPort = 8099) {
  await page.goto(`http://localhost:${serveurPort}/`);
  await page.waitForSelector('flt-semantics-placeholder', { state: 'attached', timeout: 60000 });
  await page.evaluate(() => document.querySelector('flt-semantics-placeholder').click());
  await page.waitForSelector('flt-semantics', { state: 'attached', timeout: 30000 });
  await pause(page, 800);
}

const pause = (page, ms) => page.waitForTimeout(ms);

// Texte lisible par l'accessibilité : sert aux scénarios (clics par libellé).
async function libelles(page) {
  return page.evaluate(() => [...document.querySelectorAll('flt-semantics')].map((e) => (e.getAttribute('aria-label') || e.textContent || '').trim()).filter(Boolean));
}

// Clic sur le premier élément accessible dont le libellé contient le texte.
async function toucher(page, texte, { attente = 600 } = {}) {
  const el = page.locator('flt-semantics', { hasText: texte }).last();
  await el.waitFor({ state: 'attached', timeout: 15000 });
  const b = await el.boundingBox();
  if (b) await page.mouse.click(b.x + b.width / 2, b.y + b.height / 2);
  else await el.dispatchEvent('click');
  await pause(page, attente);
}

async function photo(page, fichier) {
  fs.mkdirSync(path.dirname(fichier), { recursive: true });
  await page.screenshot({ path: fichier });
  console.log('  capture', path.relative(process.cwd(), fichier));
}

module.exports = { servir, ouvrir, charger, libelles, toucher, photo, pause, chromium };
