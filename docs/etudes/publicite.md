# Étude : publicité

Faite le 2026-12-19, pour [TODO-9.3](../todo/TODO.md) et [D-56](../07-decisions.md#d-56). Chiffres indicatifs, à vérifier.

## Cadre décidé (D-56)

Lancement sans publicité. Si elle vient : dans la liste des sorties seulement, sans utiliser la position, jamais pendant une sortie, sur le SOS ou la page de suivi, aucune pour les abonnés.

## Faits à prendre en compte

- Google Play et l'App Store exigent des déclarations (identifiant publicitaire, section sur la sécurité des données) ; sur iPhone, la fenêtre de suivi (ATT) si l'identifiant est lu.
- Règlement européen : consentement avant toute publicité personnalisée (RGPD, ePrivacy) ; une publicité non personnalisée évite la plupart des demandes de consentement.
- Régies possibles : Google AdMob, Meta Audience Network, régies françaises. Revenu typique d'une bannière : de l'ordre de 0,1 à 1 € pour 1 000 affichages selon le pays (très variable).
- Estimation de revenu : avec 1 000 utilisateurs gratuits ouvrant la liste 20 fois par mois, soit 20 000 affichages, environ 2 à 20 € par mois : négligeable au lancement.
- Coût de réalisation : 2 à 4 jours (extension de la régie, masquage pour les abonnés, déclarations des stores, mise à jour de la politique de confidentialité).

## Conclusion

Intérêt financier faible au début ; risque de confiance (application de sécurité). Décision à prendre plus tard, sur la base du nombre d'utilisateurs ([D-73](../07-decisions.md#d-73) : pas avant 50 000 utilisateurs actifs).
