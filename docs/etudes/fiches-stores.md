# Fiches des stores et soumission (TODO-8.5, TODO-8.6, TODO-8.7)

Rédigé le 2026-12-19. **Textes proposés, non validés.** Limites des stores citées de mémoire (App Store : titre et sous-titre 30 caractères, description 4 000, mots-clés 100 ; Google Play : titre 30, description courte 80, description longue 4 000) : à contrôler dans App Store Connect et la Play Console. Procédure de compte, de clé et de soumission : [étude de NautiLink](https://github.com/gmoulard/nautilink/blob/main/docs/etudes/app-store.md) et [publication-stores](publication-stores.md).

## 1. Titre et accroche ([D-60](../07-decisions.md#d-60))

| Champ | Texte | Longueur |
|-------|-------|----------|
| Titre (les deux stores) | Roadlink | 8 |
| App Store, sous-titre | Your trail, your safety, your story. | 36, **au-dessus de 30** ; l'App Store prend « Your trail, your story. » (23), [D-69](../07-decisions.md#d-69) |
| Google Play, description courte | Your trail, your safety, your story. | 36, sous 80 |

Aucun « gratuit » dans le titre ([D-55](../07-decisions.md#d-55)).

## 2. Description longue (français ; anglais en dessous)

> Roadlink vous accompagne à pied, à vélo, en roller, en moto ou autrement. Touchez « Partir » : vos amis voient où vous êtes et savent que tout va bien.
>
> • « Tout va bien » : un geste, vos amis sont rassurés.
> • Un point toutes les 5 minutes, écran éteint.
> • Notes, photos et messages vocaux, quand vous le décidez.
> • SOS : un bouton rouge prévient tous vos amis.
> • Veille : si vous ne répondez plus à « Tout va bien ? », vos amis sont prévenus.
> • Logbook et book de toutes vos aventures, avec statistiques.
> • Sans réseau, tout est gardé et part au retour du réseau.
> • Vos amis n'installent rien : un lien suffit.
>
> Partir est gratuit. Un abonnement de 15 € pour 10 ans, sans renouvellement, ajoute la conservation sans limite des photos et messages vocaux et les SMS envoyés par le serveur ; il vaut aussi dans NautiLink.
>
> Roadlink ne remplace pas les secours : en cas de danger, appelez le 112.

> English: Roadlink goes with you on foot, by bike, on skates, by motorbike or any other way. Tap “Go”: your friends see where you are and know that all is well. “All is well” in one tap; a point every 5 minutes, screen off; notes, photos and voice messages when you decide; SOS to alert all your friends; watch that alerts them if you stop answering “Are you OK?”; logbook and book of all your adventures; works without network; your friends install nothing. Going out is free; a €15 subscription for 10 years, with no renewal, adds unlimited photo and voice storage and server-sent SMS, and also works in NautiLink. Roadlink does not replace emergency services: in danger, call 112.

Mots-clés App Store (proposition) : sortie, randonnée, vélo, roller, sécurité, position, SOS, logbook, aventure, partage. Catégories (proposition) : Santé et remise en forme ou Voyages (App Store) ; Voyages et infos locales (Google Play), à choisir par l'utilisateur.

## 3. Images

Dans `docs/stores/` : icône 512 px, bannière 1024 × 500, cinq captures (fabriquées par `outils/stores.py` d'après les maquettes). À refaire depuis l'application réelle avant soumission ([TODO-3.4](../todo/TODO.md)).

## 4. Déclarations (à remplir par l'utilisateur, d'après les règles)

- Confidentialité : données collectées = position précise (en arrière-plan pendant une sortie), contacts (téléphone, e-mail des amis), photos et audio, identifiants ; non revendues ; suppression du compte dans l'application. Texte : [confidentialité](../textes/confidentialite.md) (non validé). Il faut une adresse publique pour la politique (page du site).
- Position en arrière-plan : justification, vidéo de démonstration et message avant l'autorisation, voir [veille](veille-telephone.md) et l'étude de NautiLink.
- Classement par âge, prix (gratuit avec achat intégré), achat intégré « abonnement 10 ans » : type à trancher ([D-51](../07-decisions.md#d-51)).

## 5. SMS automatiques sur Android (TODO-8.6)

[D-54](../07-decisions.md#d-54) : première version avec SMS **préremplis** que le voyageur envoie d'un geste ; la demande vient ensuite. Rien à demander tant que cette version est celle publiée.

À préparer pour la demande (formulaire de déclaration des autorisations SMS et journal d'appels de Google Play) :

- Ce que l'on demande : `SEND_SMS`, pour envoyer sans geste « Tout va bien », la veille et le SOS à des amis, écran verrouillé.
- Argument : fonction de sécurité à l'initiative de l'utilisateur, déclenchée par lui (SOS) ou par la veille qu'il a activée.
- **Risque** (règle lue de mémoire, non relue) : Google limite ces autorisations aux applications SMS ou téléphone par défaut et à quelques exceptions listées ; une application de sécurité qui envoie sans geste n'y figure probablement pas, donc refus probable. Repli : SMS préremplis ([D-54](../07-decisions.md#d-54)) et SMS envoyés par le serveur pour les abonnés ([NL-D-313](https://github.com/gmoulard/nautilink/blob/main/docs/07-decisions.md)).
- À faire : relire la politique Google Play « SMS and call log permissions » et ses exceptions, puis déposer la demande dans une mise à jour, après une première publication avec des SMS préremplis ([D-70](../07-decisions.md#d-70)).

## 6. Soumission (TODO-8.7), liste de contrôle

Non faisable sans l'utilisateur (comptes, secrets, accord). Avant d'appuyer : comptes développeur Apple et Google ; application « Roadlink » créée dans les deux consoles ; secrets GitHub ([publication-stores](publication-stores.md)) ; build signé ; fiches ci-dessus validées ; captures réelles ; politique de confidentialité en ligne ; avertissement accepté dans l'application ; compte de test pour la relecture d'Apple ; type d'achat tranché ; nom confirmé ([nom-roadlink](nom-roadlink.md)) ; serveur commun qui distingue les applications (TODO-4).
