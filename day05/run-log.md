# Jour 5 — journal

- 2026-12-04 23:50:57.105 EST — wait : jour 5, cible 2026-12-05 00:00:00.000
- 2026-12-04 23:51:01.642 EST — horloge : serveur - local = -7 ms (± 66 ms, RTT 19 ms, 12 mesures)
- 2026-12-04 23:59:38.803 EST — re-synchro : -18 ms (± 65 ms)
- 2026-12-04 23:59:38.804 EST — départ visé à 00:00:00.318 EST (heure locale), soit minuit serveur + 0.30 s
- 2026-12-05 00:00:00.318 EST — début des essais (T+0.300 s serveur)
- 2026-12-05 00:00:00.420 EST — essai 1 : HTTP 200
- 2026-12-05 00:00:00.420 EST — énoncé disponible (HTTP 200) à T+0.402 s serveur, essai 1, 100 ms après le début des essais
- 2026-12-05 00:00:00.423 EST — puzzle.md écrit (1 partie(s) visible(s), 3974 car.)
- 2026-12-05 00:00:00.476 EST — input.txt reçu à T+0.458 s serveur (input téléchargé)
- 2026-12-05 00:00:00.476 EST — affiché : énoncé + input, 56 ms après la réception de la page ; T+0.459 s serveur ; total depuis la commande 543.4 s
- 2026-12-05 00:00:13.942 EST — solve_b : shebang #!pypy, lancement avec /usr/local/bin/pypy3
- 2026-12-05 00:00:13.943 EST — course niveau 1 : solveurs a,b lancés (grâce 5 s, soumission réelle)
- 2026-12-05 00:00:13.943 EST — solveur A a fini en 0.02 s : 24395
- 2026-12-05 00:00:13.943 EST — A a fini seul : attente de l'autre solveur jusqu'à 5 s
- 2026-12-05 00:00:13.989 EST — solveur B a fini en 0.11 s : 24395
- 2026-12-05 00:00:13.989 EST — les deux solveurs concordent : 24395
- 2026-12-05 00:00:13.989 EST — soumission : gagnant A (les deux concordent), réponse 24395, 0.11 s après le lancement
- 2026-12-05 00:00:13.989 EST — POST niveau 1 réponse 24395 (solveur A), tentative 1
- 2026-12-05 00:00:14.062 EST — verdict (72 ms, HTTP 200) : right — That's the right answer! You are one gold star closer to collecting the present supplies. [Continue to Part Two]
- 2026-12-05 00:00:14.062 EST — ÉTOILE niveau 1 (réponse 24395, solveur A)
- 2026-12-05 00:00:14.122 EST — partie 2 chargée et affichée 60 ms après le verdict ; puzzle.md mis à jour
- 2026-12-05 00:00:21.750 EST — solve_b : shebang #!pypy, lancement avec /usr/local/bin/pypy3
- 2026-12-05 00:00:21.751 EST — course niveau 2 : solveurs a,b lancés (grâce 5 s, soumission réelle)
- 2026-12-05 00:00:21.753 EST — solveur A a fini en 0.04 s : 41656435
- 2026-12-05 00:00:21.753 EST — A a fini seul : attente de l'autre solveur jusqu'à 5 s
- 2026-12-05 00:00:21.995 EST — solveur B a fini en 0.28 s : 41656435
- 2026-12-05 00:00:21.995 EST — les deux solveurs concordent : 41656435
- 2026-12-05 00:00:21.995 EST — soumission : gagnant A (les deux concordent), réponse 41656435, 0.29 s après le lancement
- 2026-12-05 00:00:21.995 EST — POST niveau 2 réponse 41656435 (solveur A), tentative 1
- 2026-12-05 00:00:22.178 EST — verdict (182 ms, HTTP 200) : right — That's the right answer! You are one gold star closer to collecting the present supplies. You have completed Day 5! You can [Share] this vic
- 2026-12-05 00:00:22.178 EST — ÉTOILE niveau 2 (réponse 41656435, solveur A) — jour complété

## Écart depuis minuit (heure de Toronto)

| Étape | Heure | Écart depuis minuit |
|---|---|---|
| Énoncé disponible (HTTP 200) | 00:00:00.420 | T+0,4 s |
| ★1 acceptée (24395, solveur A, essai 1) | 00:00:14.062 | **T+14 s** |
| ★2 acceptée (41656435, solveur A, essai 1) | 00:00:22.178 | **T+22 s** |

Aucune réponse refusée : un essai par partie. Le solveur A a gagné les deux courses ; B a concordé.

- 2026-12-05 00:00:46 EST — Étape C : jour 4 (avec la scène de Claudia) poussé sur origin
- 2026-12-05 00:01 EST — Phase B : début (révision critique, ports, banc d'essai, mauvais outil, viz, README)
- 2026-12-05 00:16:35 EST — Phase B : fin (best.py révisé, 7 ports, SQL/awk/jq, verify.sh 26/26, banc d'essai, animation, README) — commit local, pas de push
