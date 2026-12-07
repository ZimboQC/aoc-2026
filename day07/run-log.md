# Jour 7 — journal

- 2026-12-06 23:51:23.004 EST — wait : jour 7, cible 2026-12-07 00:00:00.000
- 2026-12-06 23:51:27.550 EST — horloge : serveur - local = -23 ms (± 64 ms, RTT 17 ms, 12 mesures)
- 2026-12-06 23:59:38.877 EST — re-synchro : +13 ms (± 71 ms)
- 2026-12-06 23:59:38.877 EST — départ visé à 00:00:00.286 EST (heure locale), soit minuit serveur + 0.30 s
- 2026-12-07 00:00:00.287 EST — début des essais (T+0.300 s serveur)
- 2026-12-07 00:00:00.402 EST — essai 1 : HTTP 200
- 2026-12-07 00:00:00.402 EST — énoncé disponible (HTTP 200) à T+0.416 s serveur, essai 1, 110 ms après le début des essais
- 2026-12-07 00:00:00.407 EST — puzzle.md écrit (1 partie(s) visible(s), 2401 car.)
- 2026-12-07 00:00:00.408 EST — extraction automatique : partie 1 confiance haute, attendu '10185,13797' (1 ms)
- 2026-12-07 00:00:00.623 EST — input.txt reçu à T+0.636 s serveur (input téléchargé)
- 2026-12-07 00:00:00.624 EST — affiché : énoncé + input, 222 ms après la réception de la page ; T+0.638 s serveur ; total depuis la commande 517.6 s
- 2026-12-07 00:00:14.292 EST — MODE SOLO niveau 1 : solveur A seul, soumission immédiate (sans délai de grâce) si les garde-fous passent
- 2026-12-07 00:00:14.293 EST — course niveau 1 : solveurs a lancés (grâce 5 s, soumission réelle)
- 2026-12-07 00:00:14.321 EST — solveur A a fini en 0.03 s : 16535,17531
- 2026-12-07 00:00:14.322 EST — garde-fous du mode solo : OK (exemple vérifié, réponse plausible, extraction fiable)
- 2026-12-07 00:00:14.322 EST — soumission : gagnant A (seul solveur valide), réponse 16535,17531, 0.03 s après le lancement
- 2026-12-07 00:00:14.322 EST — POST niveau 1 réponse 16535,17531 (solveur A), tentative 1
- 2026-12-07 00:00:14.451 EST — verdict (128 ms, HTTP 200) : right — That's the right answer! You are one gold star closer to collecting the present supplies. [Continue to Part Two]
- 2026-12-07 00:00:14.451 EST — ÉTOILE niveau 1 (réponse 16535,17531, solveur A)
- 2026-12-07 00:00:14.478 EST — partie 2 chargée et affichée 27 ms après le verdict ; puzzle.md mis à jour
- 2026-12-07 00:00:56.575 EST — course niveau 2 : solveurs a,b lancés (grâce 5 s, soumission réelle)
- 2026-12-07 00:00:56.611 EST — solveur A HORS COURSE (0.04 s) : code 1, v = known["X"]; assert v.denominator == 1; out.append(int(v)) | KeyError: 'X'
- 2026-12-07 00:00:56.642 EST — solveur B a fini en 0.07 s : 13630,11827
- 2026-12-07 00:00:56.643 EST — soumission : gagnant B (seul solveur valide), réponse 13630,11827, 0.07 s après le lancement
- 2026-12-07 00:00:56.643 EST — POST niveau 2 réponse 13630,11827 (solveur B), tentative 1
- 2026-12-07 00:00:56.704 EST — verdict (61 ms, HTTP 200) : right — That's the right answer! You are one gold star closer to collecting the present supplies. You have completed Day 7! You can [Share] this vic
- 2026-12-07 00:00:56.705 EST — ÉTOILE niveau 2 (réponse 13630,11827, solveur B) — jour complété

## Écarts minuit → étoile (ajouté en phase B)

| Étoile | Heure (Toronto) | Écart depuis minuit | Mode | Essais |
|---|---|---|---|---|
| ★1 | 00:00:14,451 | **14 s** (14,451 s) | mode solo : solveur A seul, garde-fous OK | 1 |
| ★2 | 00:00:56,704 | **56 s** (56,704 s) | repli en course A/B : A hors course (KeyError 'X', la propagation « une seule inconnue par équation » bloque), B (élimination de Gauss exacte en Fraction) seul valide | 1 |

Heures locales de la boîte (horloge à −23 ms / +13 ms du serveur, ± 70 ms) : l'écart vaut à
quelques dizaines de millisecondes près.
