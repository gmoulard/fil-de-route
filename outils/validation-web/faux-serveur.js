// Faux serveur Roadlink pour la validation Web : répond aux appels de l'API
// interceptés par page.route. Même forme que app/test/faux_serveur.dart.
'use strict';

const PNG = Buffer.from(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
  'base64',
);

function creer(options = {}) {
  const etat = {
    appels: [],
    demarrees: {},
    journaux: {},
    alertes: [],
    terminees: options.terminees ?? [],
    parDefaut: true,
    amis: options.amis ?? [{ id: 'c1', nom: 'Claire', telephone: '+33612345678' }],
  };
  const bateaux = [
    { id: 'b1', nom: 'Randonnée à pied', type: 'voilier', appareilAssocieId: null },
    { id: 'b2', nom: 'Vélo', type: 'moteur', appareilAssocieId: null },
  ];
  const json = (statut, corps) => ({
    status: statut,
    contentType: 'application/json; charset=utf-8',
    body: corps === undefined ? '' : JSON.stringify(corps),
  });
  const erreur = (statut, code, message) => json(statut, { code, message });

  function resultat(e) {
    const { operation: op, id } = e;
    if (op === 'demarrage') {
      const c = e.contenu;
      etat.demarrees[id] = {
        id, nom: `${c.destination?.texte ?? 'Sortie'} — essai`, role: 'navigateur',
        etat: 'en_cours', bateau: { id: c.bateauId, nom: 'Randonnée à pied' },
        debut: c.debut.heureAcquisition, frequenceMinutes: c.frequenceMinutes,
        personnesABord: c.personnesABord, chefDeBord: 'Marin',
        lieuDepart: { nom: 'Port-Haliguen' },
        ...(c.destination ? { destination: c.destination } : {}),
      };
      etat.journaux[id] = [{ ...c.debut, id: `debut-${id}`, type: 'debut' }];
    } else if (op === 'evenement') {
      etat.journaux[e.navigationId]?.push({ ...e.contenu, id });
    } else if (op === 'fin') {
      const n = etat.demarrees[id];
      if (n) Object.assign(n, { etat: 'terminee', fin: e.contenu.heureAcquisition, dureeMinutes: 95, distanceMetres: 11112 });
    } else if (op === 'alerte_sos') {
      etat.alertes.push({ id, ...e.contenu });
    }
    return { id, statut: op === 'statuts_sms' ? 204 : 201 };
  }

  function repondre(methode, chemin, corps, requete) {
    etat.appels.push(`${methode} ${chemin}`);
    switch (`${methode} ${chemin}`) {
      case 'GET /v1/avertissement':
        return json(200, { version: '2026-11-24', adresseTexte: 'https://exemple/avertissement.html' });
      case 'POST /v1/comptes/par-defaut':
        return json(201, { jetonAcces: 'A1', jetonRenouvellement: 'R1', libelle: 'anonyme_042917' });
      case 'POST /v1/sessions/renouvellement':
        return json(200, { jetonAcces: 'A2', jetonRenouvellement: 'R2', expireLe: '2027-12-31T10:00:00Z' });
      case 'GET /v1/lieu': return json(200, { nom: 'Port-Haliguen' });
      case 'GET /v1/compte':
        return json(200, {
          id: 'u1', email: '', nom: 'Marin', parDefaut: true, libelle: 'anonyme_042917',
          emailsRestants: 5, emailVerifie: false, avecMotDePasse: false, langue: 'fr',
          lienPublic: true, recevoirSms: true, emailsDebut: true, push: {},
        });
      case 'PATCH /v1/compte': return json(200, {});
      case 'GET /v1/navigations':
        return json(200, {
          navigations: [
            ...Object.values(etat.demarrees),
            ...etat.terminees,
          ],
          curseurSuivant: null,
        });
      case 'GET /v1/quota':
        return json(200, { consommeMinutes: 300, disponibleMinutes: 1140, epuise: false, prochainesMinutes: [], clotureAutomatiqueLe: null, abonnement: { actif: false } });
      case 'GET /v1/bateaux': return json(200, bateaux);
      case 'GET /v1/annonces': return json(200, []);
      case 'GET /v1/contacts': return json(200, { contacts: etat.amis, supprimes: [], curseur: 'k1' });
      case 'GET /v1/fond-ecran': return erreur(404, 'introuvable', 'Introuvable.');
      case 'GET /v1/parametres':
        return json(200, { smsActifs: true, smsParType: {}, photoEnMms: false, frequenceParDefaut: 60 });
      case 'GET /v1/alertes-sos': return json(200, etat.alertes);
      case 'DELETE /v1/sessions/courante': return json(204);
      case 'POST /v1/synchronisation':
        return json(200, { resultats: (corps.elements ?? []).map(resultat) });
    }
    if (chemin.startsWith('/v1/appareils/')) return json(200, { ...corps, id: chemin.split('/').pop() });
    if (methode === 'PUT' && chemin.startsWith('/v1/alertes-sos/')) {
      etat.alertes.push({ id: chemin.split('/')[3], ...corps });
      return json(201, { ...corps, emailsEnvoyesA: [] });
    }
    if (methode === 'PUT' && chemin.startsWith('/v1/fichiers/')) return json(204);
    if (methode === 'GET' && chemin.startsWith('/v1/fichiers/'))
      return { status: 200, contentType: 'image/png', body: PNG };
    const m = chemin.match(/^\/v1\/navigations\/([^/]+)(\/evenements)?$/);
    if (m) {
      const [, id, ev] = m;
      if (methode === 'GET' && ev) {
        const j = etat.journaux[id] ?? [];
        return json(200, { evenements: j, supprimes: [], curseur: `${j.length}` });
      }
      if (methode === 'GET') {
        const n = etat.demarrees[id] ?? etat.terminees.find((t) => t.id === id);
        return n ? json(200, n) : erreur(404, 'introuvable', 'Introuvable.');
      }
      if (methode === 'POST' && ev) { resultat({ operation: 'evenement', id: corps.id, navigationId: id, contenu: corps }); return json(201, corps); }
    }
    if (methode === 'POST' && chemin === '/v1/navigations') {
      resultat({ operation: 'demarrage', id: corps.id, contenu: corps });
      return json(201, etat.demarrees[corps.id]);
    }
    if (methode === 'PUT' && /^\/v1\/navigations\/[^/]+$/.test(chemin)) {
      resultat({ operation: 'fin', id: chemin.split('/')[3], contenu: corps });
      return json(200, etat.demarrees[chemin.split('/')[3]] ?? {});
    }
    if (methode === 'PATCH' && chemin.endsWith('/parametres')) return json(200, etat.demarrees[chemin.split('/')[3]] ?? {});
    return erreur(404, 'introuvable', 'Introuvable : ' + chemin);
  }

  async function installer(page) {
    await page.route('**/nautilink/api/**', async (route) => {
      const r = route.request();
      const chemin = new URL(r.url()).pathname.replace(/^.*\/api/, '');
      let corps = null;
      try { corps = r.postDataJSON(); } catch { /* sans corps JSON */ }
      await route.fulfill(repondre(r.method(), chemin, corps ?? {}, r));
    });
  }

  return { etat, installer };
}

module.exports = { creer };
