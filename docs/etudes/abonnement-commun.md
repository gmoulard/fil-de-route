# Étude : abonnement commun

Faite le 2026-12-17, pour [D-24](../07-decisions.md#d-24), [RG-ECO-02](../02-regles-metier.md#rg-eco-02) et [RG-ECO-03](../02-regles-metier.md#rg-eco-03) (TODO-2.4).

Question : un achat fait dans NautiLink peut-il ouvrir des fonctions dans Roadlink, et inversement ?

## Apple

Source : [App Store Review Guidelines](https://developer.apple.com/app-store/review/guidelines/), lues le 2026-12-17.

| Règle | Ce qu'elle dit | Conséquence |
|-------|----------------|-------------|
| 3.1.1 | Ouvrir une fonction dans l'application : « you must use in-app purchase ». | Dans chaque application iPhone, l'abonnement doit pouvoir s'acheter par l'achat intégré d'Apple. Une clé ou un code maison est interdit. |
| 3.1.1 | Prévoir un moyen de restaurer les achats restaurables. | Bouton de restauration dans « Offre et abonnement ». |
| 3.1.3(b) | Accès permis à ce qui a été acquis « in your app on other platforms or your web site », si l'article est aussi vendu en achat intégré. | Un abonnement acheté ailleurs (Android, autre application) peut ouvrir les fonctions, à condition que Roadlink le vende aussi en achat intégré. |
| 3.1.2(a) | Renvoie à [Offering a subscription across multiple apps](https://developer.apple.com/documentation/storekit/in-app_purchase/offering_a_subscription_across_multiple_apps). | Apple prévoit le partage d'un abonnement entre applications d'un même développeur. |
| 3.1.2(a) | Abonnement renouvelable : au moins 7 jours, « available across all of the user's devices ». | Ne vise que les abonnements renouvelables ; l'abonnement de 10 ans ne se renouvelle pas (§ 2 de [04-modele-economique.md](../04-modele-economique.md)). |

Page de la documentation StoreKit sur le partage entre applications : non lue en entier (lecture interrompue) ; ses conditions exactes (même compte développeur, type d'achat accepté) restent à vérifier ([D-51](../07-decisions.md#d-51)).

## Google

Source : [Règlement sur les paiements de Google Play](https://support.google.com/googleplay/android-developer/answer/9858738), lu le 2026-12-17.

| Règle | Ce qu'elle dit | Conséquence |
|-------|----------------|-------------|
| Section 2 | Les applications qui font payer l'accès à des fonctions « must use Google Play's billing system ». | L'abonnement doit pouvoir s'acheter par la facturation Google Play dans chaque application Android. |
| Section 4 | Interdit de « lead users to a payment method other than Google Play's billing system ». | L'écran ne renvoie pas vers le site pour payer. |
| Section 5 | La monnaie virtuelle ne vaut que dans l'application qui l'a vendue. | Ne vise pas un abonnement ; ne pas présenter l'abonnement comme une monnaie. |

Le règlement ne dit rien d'un achat qui ouvre des fonctions dans une autre application. Google décrit la vente croisée entre applications : [Sell products across apps with cross-sell](https://developer.android.com/google/play/billing/cross-sell) (page non lue en entier, à vérifier, [D-51](../07-decisions.md#d-51)).

## Complément : partage entre applications chez Apple (lu le 2026-12-19)

Source : [Offering a subscription across multiple apps](https://developer.apple.com/documentation/storekit/offering-a-subscription-across-multiple-apps), documentation StoreKit lue en entier le 2026-12-19.

- Le modèle d'Apple : créer dans App Store Connect **un produit équivalent par application**, identifier l'utilisateur par **un compte commun** (Apple recommande Sign in with Apple), valider les achats **côté serveur** et accorder l'accès dans toutes les applications. C'est exactement [RG-ECO-02](../02-regles-metier.md#rg-eco-02) : un serveur et un compte communs.
- « If the user has purchased the subscription from an app, you must propagate the purchase across all the apps » : l'achat fait dans l'une doit valoir dans l'autre, et l'application vérifie l'abonnement avant d'en proposer un second (c'est [RG-ECO-03](../02-regles-metier.md#rg-eco-03)).
- Apple décrit des abonnements **renouvelables**. L'abonnement de 10 ans sans renouvellement est un autre type d'achat ([D-51](../07-decisions.md#d-51)) ; la page ne dit rien de ce cas. À trancher avec l'utilisateur (non-renouvelable ou non consommable), sans rien décider ici.
- Apple propose aussi des « subscription suites » (même abonnement dans plusieurs applications) ; page non lue, à relire avant le choix du type d'achat.

Reste ouvert : vente croisée de Google (page non lue), choix du type d'achat, validation du texte par l'utilisateur.

## Conclusion

- **Permis** : rattacher l'abonnement au compte ([RG-ECO-02](../02-regles-metier.md#rg-eco-02)) et l'honorer dans les deux applications, pourvu que chacune le vende aussi par l'achat intégré de son store (Apple 3.1.1 et 3.1.3(b), Google section 2).
- **Interdit** : ouvrir les fonctions par un code, une clé ou un paiement hors store ; renvoyer vers un autre moyen de paiement.
- **Sur l'écran d'achat** : le prix, la durée de 10 ans sans renouvellement, le fait que l'abonnement vaut aussi dans NautiLink ([RG-ECO-03](../02-regles-metier.md#rg-eco-03)), un bouton de restauration des achats ; aucun lien vers un paiement extérieur.
- **Reste à vérifier** : voir [D-51](../07-decisions.md#d-51).

Texte proposé, **non validé** :

> « Abonnement : 15 €, payé une fois, valable 10 ans, sans renouvellement automatique. Il vaut aussi dans NautiLink, avec le même compte. »
> Boutons : « S'abonner », « Restaurer mes achats ».
