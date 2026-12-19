#!/usr/bin/env node
// Validation visuelle de l'application sans téléphone : déroule les parcours
// de TODO-5.x dans la version Web, contre un faux serveur, et prend des
// captures (deviceScaleFactor 2) dans docs/validation/<langue>/.
// Usage : node valider.js [fr en de es it] [--parcours=partir,sos,...]
'use strict';
const fs = require('fs');
const path = require('path');
const P = require('./pilote');
const { creer } = require('./faux-serveur');

const RACINE = path.resolve(__dirname, '../..');
const SORTIE = path.join(RACINE, 'docs/validation');
const argsLangues = process.argv.slice(2).filter((a) => !a.startsWith('--'));
const LANGUES = argsLangues.length ? argsLangues : ['fr', 'en', 'de', 'es', 'it'];
const filtre = (process.argv.find((a) => a.startsWith('--parcours=')) ?? '').split('=')[1]?.split(',');

const MENU = { fr: /Afficher le menu/, en: /Show menu/, de: /Menü anzeigen/, es: /Mostrar menú/, it: /Mostra menu/ };
const A = { x: 47.48, y: -3.12 }; // départ
const B = { x: 47.483, y: -3.12 }; // 330 m plus loin

const terminees = [
  ['t1', 'Randonnée à pied', '2025-03-08T09:00:00+01:00', 142, 11400],
  ['t2', 'Vélo', '2025-06-14T10:00:00+02:00', 210, 46200],
  ['t3', 'Randonnée à pied', '2026-02-01T09:30:00+01:00', 95, 7800],
  ['t4', 'Balade', '2026-05-17T15:00:00+02:00', 60, 3200],
  ['t5', 'Vélo', '2026-09-26T08:00:00+02:00', 185, 38900],
].map(([id, type, debut, dureeMinutes, distanceMetres]) => ({
  id, nom: `${type} — ${debut.slice(0, 10)}`, role: 'navigateur', etat: 'terminee',
  bateau: { id: 'b1', nom: type }, debut, fin: debut, dureeMinutes, distanceMetres,
}));

function textes(langue) {
  const d = JSON.parse(fs.readFileSync(path.join(RACINE, `app/lib/l10n/app_${langue}.arb`), 'utf8'));
  return (k) => { if (!(k in d)) throw new Error(`clé absente : ${k}`); return d[k]; };
}

async function session(browser, langue, options = {}) {
  const t = textes(langue);
  const { ctx, page } = await P.ouvrir(browser, { langue, position: { latitude: A.x, longitude: A.y }, ...options });
  const serveur = creer(options.serveur);
  await serveur.installer(page);
  await P.charger(page);
  return { ctx, page, t, serveur };
}

const image = (langue, nom) => path.join(SORTIE, langue, `${nom}.png`);
async function accepter({ page, t }) {
  await P.toucher(page, t('warningAccept'));
  await P.toucher(page, t('continueLabel'), { attente: 3500 });
}
const parcours = {
  // Avertissement bêta, accueil, Partir, sortie en cours.
  async partir(browser, langue) {
    const s = await session(browser, langue);
    await P.photo(s.page, image(langue, '01-avertissement'));
    await accepter(s);
    await P.photo(s.page, image(langue, '02-accueil'));
    await P.toucher(s.page, s.t('startVoyage'), { attente: 2000 });
    await P.photo(s.page, image(langue, '03-partir'));
    await P.toucher(s.page, s.t('sendStart'), { attente: 3000 });
    await P.photo(s.page, image(langue, '04-sortie-commencee'));
    await P.toucher(s.page, s.t('ok'), { attente: 2500 });
    await P.photo(s.page, image(langue, '05-sortie-en-cours'));
    return s;
  },
  // « Tout va bien ? » : une heure sans bouger, à plus de 200 m du départ.
  async veille(browser, langue) {
    const s = await demarree(browser, langue);
    await P.deplacer(s.page, B.x, B.y);
    await P.pause(s.page, 1500);
    await P.avancer(s.page, 65 * 60e3);
    await attendre(s.page, 'veille');
    await P.photo(s.page, image(langue, '06-tout-va-bien-question'));
    await P.toucher(s.page, s.t('allGood'), { attente: 3000 });
    await P.photo(s.page, image(langue, '07-tout-va-bien-reponse'));
    return s;
  },
  // SOS depuis la sortie en cours, puis « Que faire maintenant ».
  async sos(browser, langue) {
    const s = await demarree(browser, langue);
    await P.toucher(s.page, s.t('sosButton'), { attente: 2000 });
    await P.photo(s.page, image(langue, '08-sos-confirmation'));
    await P.toucher(s.page, s.t('sosConfirm'), { attente: 4000 });
    await P.photo(s.page, image(langue, '09-sos-envoye'));
    await P.toucher(s.page, s.t('sosAfterTitle'), { attente: 2500 });
    await P.photo(s.page, image(langue, '10-sos-que-faire-maintenant'));
    return s;
  },
  // Arrêt oublié : plus de 2 h sans bouger ; heure de retour corrigée.
  async arret(browser, langue) {
    const s = await demarree(browser, langue);
    await P.avancer(s.page, 125 * 60e3);
    await attendre(s.page, 'arret');
    await P.photo(s.page, image(langue, '11-arret-oublie-proposition'));
    await P.toucher(s.page, s.t('endVoyage'), { attente: 2500 });
    // Constat : pendant le choix de l'heure, la proposition « Terminer la
    // sortie ? » s'ouvre une seconde fois par-dessus le sélecteur (elle se
    // rouvre à chaque seconde tant que l'immobilité dure). Capture telle quelle.
    await P.pause(s.page, 2500);
    await P.photo(s.page, image(langue, '12-arret-oublie-heure-recouverte'));
    // « Continuer » ferme la seconde boîte et laisse le sélecteur d'heure,
    // dont « OK » n'est pas dans l'arbre d'accessibilité : touché en bas à
    // droite de la boîte (390 × 844).
    await P.toucher(s.page, s.t('continueLabel'), { attente: 2500 });
    await P.photo(s.page, image(langue, '12b-arret-oublie-heure'));
    await s.page.mouse.click(321, 629);
    await P.pause(s.page, 4000);
    await P.photo(s.page, image(langue, '13-arret-oublie-corrigee'));
    return s;
  },
  // Book : liste des sorties et statistiques.
  async book(browser, langue) {
    const s = await session(browser, langue, { serveur: { terminees } });
    await accepter(s);
    await P.toucher(s.page, s.t('logNav'), { attente: 2500 });
    await P.photo(s.page, image(langue, '14-book-liste'));
    await P.toucher(s.page, s.t('bookStats'), { attente: 2500 });
    await P.photo(s.page, image(langue, '15-book-statistiques'));
    return s;
  },
  // Paramètres : « Mes sorties ».
  async parametres(browser, langue) {
    const s = await session(browser, langue);
    await accepter(s);
    await P.toucher(s.page, MENU[langue], { attente: 1500 });
    await P.toucher(s.page, s.t('menuSettings'), { attente: 2500 });
    await P.photo(s.page, image(langue, '16-parametres'));
    await P.montrer(s.page, s.t('settingsOutings'));
    await P.photo(s.page, image(langue, '17-parametres-mes-sorties'));
    return s;
  },
};

// Le contrôle de l'application passe toutes les minutes : attend la boîte.
const BOITES = { veille: /Tout va bien \?|All good\?|Alles in Ordnung\?|¿Todo va bien\?|Tutto bene\?/, arret: /Terminer la sortie|End the outing|Den Ausflug beenden|Terminar la salida|Terminare l'uscita/ };
async function attendre(page, quoi) {
  const fin = Date.now() + 90000;
  while (Date.now() < fin) {
    if ((await P.libelles(page)).some((l) => l.startsWith('alertdialog') && BOITES[quoi].test(l))) { await P.pause(page, 1500); return; }
    await P.pause(page, 1000);
  }
  throw new Error(`boîte ${quoi} jamais affichée`);
}

async function demarree(browser, langue) {
  const s = await session(browser, langue, {});
  await accepter(s);
  await P.toucher(s.page, s.t('startVoyage'), { attente: 2000 });
  await P.toucher(s.page, s.t('sendStart'), { attente: 3000 });
  await P.toucher(s.page, s.t('ok'), { attente: 2500 });
  return s;
}

(async () => {
  const serveur = await P.servir();
  const browser = await P.chromium.launch();
  const echecs = [];
  for (const langue of LANGUES) {
    for (const [nom, f] of Object.entries(parcours)) {
      if (filtre && !filtre.includes(nom)) continue;
      console.log(`${langue} / ${nom}`);
      let s;
      try { s = await f(browser, langue); } catch (e) { console.log(`  ÉCHEC : ${e.message}`); echecs.push(`${langue}/${nom} : ${e.message}`); }
      await s?.ctx.close();
    }
  }
  await browser.close();
  serveur.close();
  if (echecs.length) { console.log('\nÉchecs :\n' + echecs.join('\n')); process.exitCode = 1; }
})();
