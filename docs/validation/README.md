# Validation visuelle sans téléphone

Captures de la version Web de l'application, prises par `outils/validation-web/` (voir son [README](../../outils/validation-web/README.md)) : cinq langues (`fr`, `en`, `de`, `es`, `it`), un dossier par langue, mêmes noms de fichiers, 390 × 844 points à `deviceScaleFactor` 2. Le français sert de référence. Les captures se régénèrent avec `node outils/validation-web/valider.js` ; elles ne remplacent pas un essai sur un vrai téléphone.

Le serveur est un faux serveur : les données (types de sortie, sorties du book, amis) sont celles du script, pas celles d'un compte.

## Une image = un écran à valider

| Image | Ce qu'elle permet de valider | Action |
|-------|------------------------------|--------|
| `01-avertissement` | Avertissement bêta du premier lancement, texte et case à cocher | premier lancement |
| `02-accueil` | Accueil : « Partir », « Reprendre la dernière sortie », « Liste des sorties », « SOS - Problème » | TODO-5.4 |
| `03-partir` | Écran de départ : types de sortie en pastilles, nom, délai « Pas de réseau », amis alertés | TODO-5.4 |
| `04-sortie-commencee` | Résultat du début de la sortie (envoi au serveur) | TODO-5.4 |
| `05-sortie-en-cours` | Sortie en cours : chronomètre, boutons, logbook, « Paramètres de la sortie » | TODO-5.5, TODO-5.21 |
| `06-tout-va-bien-question` | Question « Tout va bien ? » après 1 heure à plus de 200 m du départ sans bouger : texte, compte à rebours, trois réponses | TODO-5.16 |
| `07-tout-va-bien-reponse` | Après la réponse « Tout va bien » : événement dans le logbook | TODO-5.6, TODO-5.16 |
| `08-sos-confirmation` | Confirmation du SOS : texte, problème rencontré prérempli | TODO-5.8 |
| `09-sos-envoye` | Résultat du SOS : position, serveur, « Que faire maintenant » | TODO-5.8 |
| `10-sos-que-faire-maintenant` | Écran « Que faire maintenant » : les cinq conseils (112, 114, calme, abri, batterie) | TODO-5.8 |
| `11-arret-oublie-proposition` | Proposition « Terminer la sortie ? » après plus de 2 heures à moins de 20 m | TODO-5.7 |
| `12-arret-oublie-heure-recouverte` | Le sélecteur d'heure de retour, recouvert par une seconde proposition (voir « Constats ») | TODO-5.7 |
| `12b-arret-oublie-heure` | Sélecteur « Heure réelle de retour » | TODO-5.7 |
| `13-arret-oublie-corrigee` | Résultat « Corrigée : arrêt oublié jusqu'à … » | TODO-5.7 |
| `14-book-liste` | « Liste des sorties » : filtres par type, regroupement, une ligne par sortie | TODO-5.10, TODO-5.18 |
| `15-book-statistiques` | Statistiques : total, par année, par type de sortie | TODO-5.10 |
| `16-parametres` | « Paramètres » : compte, protection, réglages | TODO-5.13 |
| `17-parametres-mes-sorties` | Rubrique « Mes sorties » : lien de chaque aventure, rappel d'arrêt, veille, délais, types, SMS | TODO-5.13 |

## Constats relevés en les préparant

Non corrigés ici (hors du sujet de cette action), à traiter ou à écarter :

- **Libellé brut dans le logbook** : après « Tout va bien », la ligne s'affiche `tout_va_bien` dans les cinq langues (`07-tout-va-bien-reponse`), au lieu d'un texte traduit.
- **Proposition d'arrêt rouverte** : pendant le choix de l'heure de retour, « Terminer la sortie ? » s'ouvre une seconde fois par-dessus le sélecteur (`12-arret-oublie-heure-recouverte`), car la proposition se redéclenche à chaque seconde tant que le téléphone n'a pas bougé. « Continuer » ferme la seconde boîte.
- **Distance en milles** : une sortie de 3,2 km s'affiche « 2 milles » dans « Liste des sorties » (`14-book-liste`, ligne de la balade) ; le français et le reste de l'écran parlent en km.
- **Types de sortie non traduits** : « Randonnée à pied », « Vélo », « Balade » restent en français dans les autres langues (ce sont les types du compte du script ; à confirmer pour les types de base).

## Ce que la version Web ne peut PAS valider

Les captures disent comment l'écran se présente et s'enchaîne. Elles ne disent rien de ce qui dépend du téléphone :

- **GPS** : position, précision, économie de batterie, reprise après coupure. Le script simule une position (réglage de construction `ROADLINK_VALIDATION_WEB`) ; ni la qualité du signal ni le GPS en arrière-plan ne sont vérifiés.
- **Son et vibrations** : « Tout va bien ? » ne sonne ni ne vibre sur le Web.
- **Notifications natives** : push, avis de clôture, notification touchée.
- **Veille de l'écran et écran éteint** : « Tout va bien ? » téléphone verrouillé ou en silencieux (critère de TODO-5.16), arrêt du suivi quand l'application est mise en arrière-plan.
- **SMS, photos, notes vocales, achat dans l'application, connexion Google ou Apple** : absents du Web (`kIsWeb`).
- **Base locale et file d'attente** : sur le Web la base est en mémoire, rien ne survit à la fermeture de la page ; les essais sans Internet, sans réseau et sans GPS (critères de TODO-5.8) restent à faire sur un vrai téléphone.
- **Rendu sur Android et iPhone** : polices, découpe de l'écran, clavier, boîtes du système (le sélecteur d'heure est celui de Flutter, pas celui du système).
- **Heure** : seule `Date` est décalée par le script pour « passer » 1 h ou 2 h ; le vrai comportement des minuteries du téléphone en veille n'est pas essayé.
