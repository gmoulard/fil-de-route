# Fil de Route — Parcours utilisateur

Les règles citées font foi. Un parcours ne crée aucune règle.

## 1. Première ouverture

1. L'accueil présente l'application : « Commencer » ou « J'ai déjà un compte ».
2. « Commencer » fait accepter l'avertissement bêta, puis crée un compte par défaut (NL-RG-CPT-18).
3. « J'ai déjà un compte » mène à la connexion. Un compte NautiLink s'ouvre avec les mêmes identifiants ([RG-APP-02](02-regles-metier.md#rg-app-02)).

## 2. Partir

1. Le voyageur choisit un type de sortie ; le dernier utilisé est déjà sélectionné ([RG-TYP-04](02-regles-metier.md#rg-typ-04)).
2. Il donne un nom à l'aventure s'il le souhaite et vérifie les amis alertés ([RG-SOR-02](02-regles-metier.md#rg-sor-02)).
3. « Partir » demande la localisation si besoin, envoie le départ et ouvre la sortie en cours.

## 3. En route

1. Un point part toutes les 5 minutes, écran éteint compris ([RG-SOR-03](02-regles-metier.md#rg-sor-03)).
2. « Tout va bien » rassure d'un geste ([RG-SOR-05](02-regles-metier.md#rg-sor-05)).
3. « Note », « Photo » et « Voix » partagent un moment ([RG-SOR-07](02-regles-metier.md#rg-sor-07)).
4. « Vitesse et cap » s'ouvre à la demande ([RG-VIT-01](02-regles-metier.md#rg-vit-01)).
5. Sans réseau, tout est gardé sur le téléphone et part au retour du réseau ([RG-LOG-03](02-regles-metier.md#rg-log-03)).

## 4. Rentrer

1. « Je suis rentré », puis une confirmation ([RG-SOR-08](02-regles-metier.md#rg-sor-08)).
2. En cas d'oubli, l'application rappelle d'arrêter, puis propose l'heure réelle de retour ([RG-SOR-09](02-regles-metier.md#rg-sor-09), [RG-SOR-10](02-regles-metier.md#rg-sor-10)).
3. La page de l'aventure s'ouvre dans le book : carte, chiffres, logbook.

## 5. Suivre un proche

1. L'ami reçoit le départ par e-mail ou par SMS, avec le lien de l'aventure.
2. La page de suivi donne des phrases simples avec leur heure, la carte et les moments ([RG-WEB-01](02-regles-metier.md#rg-web-01)).
3. L'ami ne peut rien modifier.

## 6. SOS

1. « SOS », puis la confirmation ([RG-SOS-02](02-regles-metier.md#rg-sos-02)).
2. Tous les amis sont prévenus par tous les moyens connus.
3. « Que faire maintenant » rappelle d'appeler le 112 ([RG-SOS-04](02-regles-metier.md#rg-sos-04)).
4. Si le voyageur ne peut plus presser le SOS, le téléphone demande « Tout va bien ? ». Sans réponse, ou sans position pendant 1 heure, tous ses amis sont prévenus ([RG-VEI-01](02-regles-metier.md#rg-vei-01)).

## 7. Partir à plusieurs

Règles : [RG-GRP-01](02-regles-metier.md#rg-grp-01) à [RG-GRP-03](02-regles-metier.md#rg-grp-03) ; écrans à dessiner avec les maquettes (TODO-3.3).
