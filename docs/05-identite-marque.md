# Fil de Route — Identité de marque

Thème : l'aventure, dans le style d'une affiche de parc naturel en aplats.

## 1. Nom et accroche

- Nom : **Fil de Route**, avec F et R majuscules ([D-06](07-decisions.md#d-06)). Vérification du nom : [Q-01](06-questions-ouvertes.md#q-01).
- Accroche : « Fil de Route, le road book gratuit de vos aventures. »
- « Logbook » et « book » restent des mots de l'application, pas du nom ([D-07](07-decisions.md#d-07)).

## 2. Idée

Une affiche de parc naturel : montagnes, collines à courbes de niveau et lacs en aplats verts. Le fil jaune sert à la fois de sentier, de tracé et de logbook ([D-15](07-decisions.md#d-15)).

## 3. Logo

| Fichier | Usage |
|---------|-------|
| [`marque/logo.svg`](marque/logo.svg) | Logo complet, au-dessus de 64 px. |
| [`marque/logo-petit.svg`](marque/logo-petit.svg) | Version simplifiée, 64 px et moins : favicon, notifications, petites icônes. |

- **Symbole** : un écusson aux coins arrondis. Dans le ciel, une rose des vents jaune ; deux sommets enneigés ; la forêt en bas. Le fil jaune, cerné d'encre, serpente du bas jusqu'à un point d'arrivée blanc près du sommet.
- **Version simplifiée** : une seule montagne sans neige, une rose à 4 pointes plus grande, un fil deux fois plus épais, sans point d'arrivée.
- **Nom** : « Fil de Route » en Bricolage Grotesque ExtraBold, souligné par le fil jaune qui ondule ; l'accroche dessous, en Figtree.
- **Déclinaisons** : symbole seul (icône des applications), symbole et nom côte à côte, nom en blanc sur fond sombre. Sur fond jaune, version deux tons : ciel jaune, montagnes encre, fil et rose blancs, soulignement encre.

## 4. Couleurs

| Nom | Couleur | Rôle |
|-----|---------|------|
| Encre | `#14231C` | Texte, contour du fil |
| Encre douce | `#4B5F55` | Texte secondaire |
| Neige | `#F1F5F2` | Fond des pages, neige des sommets |
| Lichen | `#DCE7E0` | Fond des cadres et des tuiles |
| Vert sapin | `#173B2D` | Boutons, en-têtes, fond de l'icône |
| Forêt | `#2E6049` | Liens, courbes de niveau des cartes |
| Versant | `#9DBFAE` | Montagnes des illustrations |
| Ciel | `#C5DDD6` | Ciel, fonds de carte |
| Fil jaune | `#FFC61A` | Fil, tracés, rose des vents, bouton « Partir », « Tout va bien » |
| Alerte | `#C22F2F` | SOS |

Proportions : environ 60 % neige et ciel, 25 % verts, 10 % encre, 5 % jaune. Le jaune signale ce qui avance. Le rouge est réservé au SOS et au mode nuit de « Vitesse et cap ».

### Thème sombre

Fond vert sapin presque noir, texte clair (neige), fil jaune pour les tracés et l'action principale ; le rouge reste réservé au SOS ([D-35](07-decisions.md#d-35)). Fond des écrans : aplats et collines à courbes de niveau, jamais de photo.

## 5. Typographie

Titres et chiffres de sortie en Bricolage Grotesque (ExtraBold), textes et boutons en Figtree (15 à 18 px), toutes deux sous licence OFL et incluses dans l'application.

## 6. Le fil

- Toujours jaune, cerné d'encre, aux bouts arrondis.
- Jamais droit : il serpente comme un sentier.
- Points blancs : étapes et moments. Point jaune : position actuelle.
- Il relie le tracé sur la carte, la ligne du temps des moments et le soulignement du logo.

## 7. Pictogrammes

Trait de 2 px aux bouts arrondis, en vert sapin, sur une tuile lichen aux coins de 18 px. Pas d'emoji.

## 8. Formes et boutons

- Boutons en pilule, cibles d'au moins 44 px : « Partir » en jaune, « Je suis rentré » en vert sapin, « SOS » en rouge.
- Cartes et tuiles aux coins de 16 à 28 px.
- Pas d'ombre, sauf pour un panneau posé sur la carte.

## 9. Illustration

Aplats sans dégradé : ciel, versants et collines, trois plans au plus, neige sur les sommets. Pas de rangée de sapins : les collines et les cartes portent des courbes de niveau, d'un ton plus clair que leur fond. Les photos des voyageurs restent dans leurs moments.

## 10. Ton

Phrases courtes, au « vous ». On parle de ce que fait le téléphone, jamais de l'état supposé de la personne. Un message d'attente ne doit pas inquiéter : « Pas de réseau depuis 30 min », pas « Position perdue ».

## 11. Reste à faire

Icônes de l'application : `outils/icones.py` les fabrique toutes à partir de ce logo. Images des stores : `outils/stores.py` les fabrique dans [`stores/`](stores/), à partir des maquettes ; légendes au « vous », sans « gratuit » ([Q-01](06-questions-ouvertes.md#q-01)). Reste la validation : [TODO-3.4](todo/TODO.md).
