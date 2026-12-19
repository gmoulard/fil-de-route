# Étude : faire sonner le téléphone et détecter l'immobilité

Faite le 2026-12-17, pour [TODO-2.5](../todo/TODO.md), [RG-VEI-02](../02-regles-metier.md#rg-vei-02) et [D-31](../07-decisions.md#d-31). Choix retenu : notification normale, sans sonnerie forcée ([D-50](../07-decisions.md#d-50)).

La question « Tout va bien ? » doit sonner et vibrer toutes les 2 minutes ([RG-VEI-02](../02-regles-metier.md#rg-vei-02)), téléphone en poche, en veille, souvent en silencieux.

## Règles lues

| Plateforme | Source | Ce qu'elle dit |
|------------|--------|----------------|
| Android 14 et plus | [Limites des intents plein écran (AOSP)](https://source.android.com/docs/core/permissions/fsi-limits) | Permission accordée seulement aux applications « that provide calling and alarm functionalities ». Google Play la retire à l'installation aux autres ; l'utilisateur peut l'accorder dans « Accès spéciaux des applications ». Sans elle : notification en haut de l'écran pendant 60 secondes, sans plein écran. |
| Android | [Activity Recognition Transition API](https://developer.android.com/develop/sensors-and-location/location/transitions) | Types reconnus, dont `STILL` ; permission `ACTIVITY_RECOGNITION` ; « The latency of event detection might vary by device ». |
| Android | [Article du blog Android (2018)](https://android-developers.googleblog.com/2018/03/activity-recognitions-new-transition.html) | Le système signale seulement « when a user's activity has changed » ; gains de batterie rapportés par deux éditeurs, non mesurés par Google. |
| iPhone, iOS 26 et plus | [AlarmKit](https://developer.apple.com/documentation/alarmkit) et [Scheduling an alarm with AlarmKit](https://developer.apple.com/documentation/alarmkit/scheduling-an-alarm-with-alarmkit) | AlarmKit existe. Une alarme « overrides both a device's focus and silent mode ». Autorisation demandée au voyageur (clé `NSAlarmKitUsageDescription`) ; refusée, l'alarme ne sonne pas. |
| iPhone | [Forum Apple, Critical Alerts](https://developer.apple.com/forums/thread/106042) | Droit sur demande à Apple ; public « significantly restricted ». Aucune liste d'applications admises n'est publiée. |

Relu le 2026-12-19 : [`AlarmManager.setAlarmClock`](https://developer.android.com/reference/android/app/AlarmManager) programme une alarme qui part aussi en mode Doze (économie d'énergie) et exige la permission `SCHEDULE_EXACT_ALARM` (accordée par le voyageur, retirée : les alarmes sont supprimées) ; le silencieux et « Ne pas déranger » restent à vérifier sur un téléphone.

Toujours non relus faute d'accès pendant l'étude, à vérifier avant de développer : [`AlarmManager.setAlarmClock`](https://developer.android.com/reference/android/app/AlarmManager) et les permissions d'alarme exacte, l'accès « Ne pas déranger » ([`NotificationManager`](https://developer.android.com/reference/android/app/NotificationManager)), les types de service de premier plan, Time Sensitive ([`UNNotificationInterruptionLevel`](https://developer.apple.com/documentation/usernotifications/unnotificationinterruptionlevel)), [`CMMotionActivityManager`](https://developer.apple.com/documentation/coremotion/cmmotionactivitymanager), [significant location changes](https://developer.apple.com/documentation/corelocation/cllocationmanager/startmonitoringsignificantlocationchanges()) et le géorepérage.

## Ce qui sonne vraiment

| Moyen | Silencieux | « Ne pas déranger » / Concentration | Écran verrouillé | Condition |
|-------|------------|-------------------------------------|------------------|-----------|
| Notification ordinaire (Android, iPhone) | Non | Non | Bannière | Aucune |
| Android : alarme plein écran | À vérifier (canal d'alarme) | À vérifier | Plein écran | Permission plein écran : retirée par Google Play hors réveil et appels |
| Android : alarme sans permission plein écran | À vérifier | À vérifier | Notification 60 s | Aucune |
| iPhone : Time Sensitive | Non (à vérifier) | Passe selon réglage du voyageur (à vérifier) | Bannière | Aucune |
| iPhone : AlarmKit (iOS 26+) | Oui | Oui | Alarme système | Accord du voyageur |
| iPhone : Critical Alerts | Oui (à vérifier) | Oui (à vérifier) | Bannière | Droit accordé par Apple, rare |

Rien ne sonne : téléphone éteint, batterie vide, application arrêtée de force, autorisation refusée, iPhone avant iOS 26 sans Critical Alerts. Ces cas sont couverts par l'alerte du serveur après 1 heure sans point ([RG-VEI-04](../02-regles-metier.md#rg-vei-04)) seulement si le téléphone n'envoie plus rien ; un téléphone immobile qui envoie toujours ses points n'est pas couvert.

## Approche proposée (non validée)

- Immobilité : utiliser les points déjà reçus pour la trace (distance de 50 mètres sur 1 heure) ; en complément, `STILL` sur Android et `CMMotionActivity` sur iPhone pour réduire la fréquence GPS quand le voyageur ne bouge pas.
- Android : canal de notification de catégorie alarme ; demander la permission plein écran en expliquant la veille, sinon se contenter de la notification de 60 secondes.
- iPhone : AlarmKit sur iOS 26 et plus, une alarme toutes les 2 minutes pendant 10 minutes ; Time Sensitive avant iOS 26 ; demander Critical Alerts à Apple sans compter dessus.
- Le dire au voyageur au départ si son téléphone ne pourra pas sonner en silencieux.

## Paquets Flutter envisageables (non évalués)

| Besoin | Paquet |
|--------|--------|
| Notifications, canaux, plein écran, Time Sensitive, Critical Alerts | `flutter_local_notifications` |
| Alarme Android, iPhone | `alarm` |
| Activité (`STILL`, `CMMotionActivity`) | `flutter_activity_recognition` |
| Position en arrière-plan | `geolocator`, `flutter_background_geolocation` (payant sur Android) |
| AlarmKit | aucun paquet connu : code natif via un canal de plateforme |
