# Jour 6 — journal

- 2026-12-05 23:55:46.827 EST — wait : jour 6, cible 2026-12-06 00:00:00.000
- 2026-12-05 23:55:51.340 EST — horloge : serveur - local = +2 ms (± 28 ms, RTT 17 ms, 12 mesures)
- 2026-12-05 23:59:38.813 EST — re-synchro : -29 ms (± 66 ms)
- 2026-12-05 23:59:38.814 EST — départ visé à 00:00:00.329 EST (heure locale), soit minuit serveur + 0.30 s
- 2026-12-06 00:00:00.329 EST — début des essais (T+0.300 s serveur)
- 2026-12-06 00:00:00.473 EST — essai 1 : HTTP 200
- 2026-12-06 00:00:00.473 EST — énoncé disponible (HTTP 200) à T+0.444 s serveur, essai 1, 141 ms après le début des essais
- 2026-12-06 00:00:00.478 EST — puzzle.md écrit (1 partie(s) visible(s), 2013 car.)
- 2026-12-06 00:00:00.479 EST — extraction automatique : partie 1 confiance haute, attendu 6 (1 ms)
- 2026-12-06 00:00:00.605 EST — input.txt reçu à T+0.575 s serveur (input téléchargé)
- 2026-12-06 00:00:00.606 EST — affiché : énoncé + input, 132 ms après la réception de la page ; T+0.577 s serveur ; total depuis la commande 253.8 s
- 2026-12-06 00:00:12.736 EST — MODE SOLO niveau 1 : solveur A seul, soumission immédiate (sans délai de grâce) si les garde-fous passent
- 2026-12-06 00:00:12.737 EST — course niveau 1 : solveurs a lancés (grâce 5 s, soumission réelle)
- 2026-12-06 00:00:13.616 EST — solveur A a fini en 0.88 s : 1072
- 2026-12-06 00:00:13.617 EST — garde-fous du mode solo : OK (exemple vérifié, réponse plausible, extraction fiable)
- 2026-12-06 00:00:13.617 EST — soumission : gagnant A (seul solveur valide), réponse 1072, 0.88 s après le lancement
- 2026-12-06 00:00:13.617 EST — POST niveau 1 réponse 1072 (solveur A), tentative 1
- 2026-12-06 00:00:13.744 EST — verdict (127 ms, HTTP 200) : right — That's the right answer! You are one gold star closer to collecting the present supplies. [Continue to Part Two]
- 2026-12-06 00:00:13.744 EST — ÉTOILE niveau 1 (réponse 1072, solveur A)
- 2026-12-06 00:00:13.768 EST — partie 2 chargée et affichée 23 ms après le verdict ; puzzle.md mis à jour
- 2026-12-06 00:00:30.999 EST — MODE SOLO niveau 2 : solveur A seul, soumission immédiate (sans délai de grâce) si les garde-fous passent
- 2026-12-06 00:00:31.003 EST — course niveau 2 : solveurs a lancés (grâce 5 s, soumission réelle)
- 2026-12-06 00:00:31.022 EST — solveur A a fini en 0.02 s : 31,38
- 2026-12-06 00:00:31.023 EST — garde-fous du mode solo : OK (exemple vérifié, réponse plausible, extraction fiable)
- 2026-12-06 00:00:31.023 EST — soumission : gagnant A (seul solveur valide), réponse 31,38, 0.03 s après le lancement
- 2026-12-06 00:00:31.023 EST — POST niveau 2 réponse 31,38 (solveur A), tentative 1
- 2026-12-06 00:00:31.140 EST — verdict (116 ms, HTTP 200) : right — That's the right answer! You are one gold star closer to collecting the present supplies. You have completed Day 6! You can [Share] this vic
- 2026-12-06 00:00:31.140 EST — ÉTOILE niveau 2 (réponse 31,38, solveur A) — jour complété

## Écart depuis minuit (heure de Toronto)

| Étape | Heure | Écart depuis minuit |
|---|---|---|
| Énoncé disponible (HTTP 200) | 00:00:00.473 | T+0,5 s |
| Input reçu | 00:00:00.605 | T+0,6 s |
| ★1 acceptée (1072, solveur A, essai 1) | 00:00:13.744 | **T+13,7 s** |
| ★2 acceptée (31,38, solveur A, essai 1) | 00:00:31.140 | **T+31,1 s** |

Mode solo avec garde-fous les deux fois (solveur A seul, soumis dès que les garde-fous passent :
exemple vérifié, réponse plausible, extraction fiable). Pas de repli en course A/B. Aucune réponse
refusée : un essai par partie.

- 2026-12-06 00:03:04 EST — Phase B : début (notes, juge indépendant, best.py, ports, banc d'essai, mauvais outil, viz, README)
- 2026-12-06 00:14:56 EST — Phase B : verify.sh 22/22, banc d'essai, animation ; rédaction des README
- 2026-12-06 00:17:57 EST — Phase B : fin (solve_b.py juge, best.py révisé, 7 ports, SQL/awk, verify.sh 22/22, banc d'essai, animation, README) — commit local, pas de push
