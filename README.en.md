# Roadlink

**Roadlink, the free road book of your adventures.**

[Français](README.md) · English

Translation of the [French README](README.md), which prevails.

Roadlink is a mobile app for setting out with peace of mind, on foot, on skates, by bike or any other way. Your friends see where you are and know that all is well. You share a moment when you feel like it, and every outing joins your book of adventures.

![Departure, outing in progress, tracking page and book](docs/maquettes/apercu.png)

*Mock-ups: the app is under development, there is nothing to install yet.*

Roadlink uses the same server as [NautiLink](https://github.com/gmoulard/nautilink), its sister app for the sea: one account, one list of friends and one subscription for both.

## Versions

| Component | Version | Latest change |
|-----------|---------|---------------|
| Mobile app (Android, iPhone) | 0.3.0, to try, nothing validated on a phone yet | Maps like NautiLink: GPS log and track, tile preloading, small map that opens full screen; before: Mobile network coverage, maps through the server relay, outing history fixed; before: Outings on land, "All good?" and watch, SOS on land, forgotten stop, book and statistics, adventure with several people, shared subscription |
| Website | 0.3.0, on [GitHub Pages](https://gmoulard.github.io/roadlink/) | Single page with sections, modelled on the NautiLink site, in French and English; FAQ, use cases, warning, terms and privacy (texts not validated) |
| Shared server | see [NautiLink](https://github.com/gmoulard/nautilink/blob/main/README.en.md) | |

## Download the mobile app

The Android APK and the (unsigned) iPhone IPA are in the [latest release](https://github.com/gmoulard/roadlink/releases/latest), with their `SHA256SUMS.txt` checksums: `roadlink-android.apk`, `roadlink-iphone.ipa`. Not yet ready to really install (screens are still maritime); build described in [publication-stores.md](docs/etudes/publication-stores.md) (French).

## Documents

The documents are in French. Start with the [scope](docs/01-cahier-des-charges.md), the [business rules](docs/02-regles-metier.md), the [roadmap](docs/todo/TODO.md) and the [mock-ups](docs/maquettes/README.md).

## Licence

Copyright (c) 2026 gmoulard. All rights reserved, as for NautiLink: the code and documents are visible for information only, with no licence to use them. See [`LICENSE`](LICENSE).
