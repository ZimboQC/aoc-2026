# Jour 8 — journal

- 2026-12-07 23:55:09.216 EST — wait : jour 8, cible 2026-12-08 00:00:00.000
- 2026-12-07 23:55:13.818 EST — horloge : serveur - local = -39 ms (± 71 ms, RTT 30 ms, 12 mesures)
- 2026-12-07 23:59:38.827 EST — re-synchro : +70 ms (± 63 ms)
- 2026-12-07 23:59:38.828 EST — départ visé à 23:59:59.929 EST (heure locale), soit minuit serveur + 0.00 s
- 2026-12-07 23:59:59.930 EST — début des essais (T+0.000 s serveur)
- 2026-12-08 00:00:00.050 EST — essai 1 : HTTP 200
- 2026-12-08 00:00:00.050 EST — énoncé disponible (HTTP 200) à T+0.121 s serveur, essai 1, 116 ms après le début des essais
- 2026-12-08 00:00:00.052 EST — puzzle.md écrit (1 partie(s) visible(s), 3539 car.)
- 2026-12-08 00:00:00.053 EST — extraction automatique : partie 1 confiance haute, attendu 'dceacbed' (1 ms)
- 2026-12-08 00:00:00.118 EST — input.txt reçu à T+0.189 s serveur (input téléchargé)
- 2026-12-08 00:00:00.119 EST — affiché : énoncé + input, 69 ms après la réception de la page ; T+0.190 s serveur ; total depuis la commande 290.9 s
- 2026-12-08 00:00:07.920 EST — go : 9 ligne(s) insérée(s) dans solve_a.py (bloc CODE 1), compilation OK (1 ms)
- 2026-12-08 00:00:07.921 EST — solve_a : python3 ET pypy3 en parallèle (le premier fini gagne)
- 2026-12-08 00:00:07.922 EST — MODE SOLO niveau 1 : solveur A seul, soumission immédiate (sans délai de grâce) si les garde-fous passent
- 2026-12-08 00:00:07.923 EST — course niveau 1 : solveurs a lancés (grâce 5 s, soumission réelle)
- 2026-12-08 00:00:07.953 EST — solveur A a fini en 0.03 s : fhdfgshdrwgshqhd
- 2026-12-08 00:00:07.954 EST — solveur A : interpréteur gagnant = python3 18 ms
- 2026-12-08 00:00:07.954 EST — garde-fous du mode solo : OK (exemple vérifié, réponse plausible, extraction fiable)
- 2026-12-08 00:00:07.954 EST — soumission : gagnant A (seul solveur valide), réponse fhdfgshdrwgshqhd, 0.03 s après le lancement
- 2026-12-08 00:00:07.954 EST — POST niveau 1 réponse fhdfgshdrwgshqhd (solveur A), tentative 1
- 2026-12-08 00:00:08.150 EST — verdict (195 ms, HTTP 200) : right — That's the right answer! You are one gold star closer to collecting the present supplies. [Continue to Part Two]
- 2026-12-08 00:00:08.150 EST — ÉTOILE niveau 1 (réponse fhdfgshdrwgshqhd, solveur A)
- 2026-12-08 00:00:08.190 EST — partie 2 chargée et affichée 40 ms après le verdict ; puzzle.md mis à jour
- 2026-12-08 00:00:19.170 EST — go : 14 ligne(s) insérée(s) dans solve_a.py (bloc CODE 2), compilation OK (1 ms)
- 2026-12-08 00:00:19.238 EST — go : 20 ligne(s) insérée(s) dans solve_b.py (bloc CODE 2), compilation OK (1 ms)
- 2026-12-08 00:00:19.239 EST — solve_a : python3 ET pypy3 en parallèle (le premier fini gagne)
- 2026-12-08 00:00:19.241 EST — solve_b : python3 ET pypy3 en parallèle (le premier fini gagne)
- 2026-12-08 00:00:19.244 EST — course niveau 2 : solveurs a,b lancés (grâce 5 s, soumission réelle)
- 2026-12-08 00:00:19.272 EST — solveur A a fini en 0.03 s : frwhsgfdqfrwgsdh
- 2026-12-08 00:00:19.272 EST — solveur A : interpréteur gagnant = python3 17 ms
- 2026-12-08 00:00:19.272 EST — A a fini seul : attente de l'autre solveur jusqu'à 5 s
- 2026-12-08 00:00:19.273 EST — solveur B a fini en 0.03 s : frwhsgfdqfrwgsdh
- 2026-12-08 00:00:19.273 EST — solveur B : interpréteur gagnant = python3 17 ms
- 2026-12-08 00:00:19.273 EST — les deux solveurs concordent : frwhsgfdqfrwgsdh
- 2026-12-08 00:00:19.273 EST — soumission : gagnant A (les deux concordent), réponse frwhsgfdqfrwgsdh, 0.04 s après le lancement
- 2026-12-08 00:00:19.273 EST — POST niveau 2 réponse frwhsgfdqfrwgsdh (solveur A), tentative 1
- 2026-12-08 00:00:19.410 EST — verdict (137 ms, HTTP 200) : right — That's the right answer! You are one gold star closer to collecting the present supplies. You have completed Day 8! You can [Share] this vic
- 2026-12-08 00:00:19.411 EST — ÉTOILE niveau 2 (réponse frwhsgfdqfrwgsdh, solveur A) — jour complété

## Écarts minuit → étoile (ajouté en phase B)

| Étoile | Heure (Toronto) | Écart depuis minuit | Mode | Essais |
|---|---|---|---|---|
| ★1 | 00:00:08,150 | **8 s** (8,150 s) | mode solo : solveur A seul (simulation directe), garde-fous OK, python3 gagnant (18 ms) | 1 |
| ★2 | 00:00:19,411 | **19 s** (19,411 s) | repli en course A/B (confiance d'extraction moyenne : l'exemple de la partie 2 n'est pas introduit par « For example ») : A (remontée avec isqrt) et B (remontée par recherche binaire) concordent, python3 gagnant (17 ms chacun) | 1 |

- Partie 1 : énoncé et input affichés à 00:00:00,119 ; `go` à 00:00:07,920. **Tour de l'agent ≈ 7,8 s**
  (lecture de l'énoncé, écriture des 9 lignes de code, envoi) ; ensuite 0,03 s de calcul et 196 ms
  de soumission/verdict.
- Partie 2 : partie 2 affichée à 00:00:08,190 ; `go` A à 00:00:19,170 et B à 00:00:19,238
  (**tour de l'agent ≈ 11,0 s** pour écrire les deux solveurs) ; 0,03 s de calcul, 137 ms de verdict.

Heures locales de la boîte (horloge à −39 ms / +70 ms du serveur, ± 70 ms) : l'écart vaut à
quelques dizaines de millisecondes près.
