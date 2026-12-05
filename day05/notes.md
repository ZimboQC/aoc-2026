# Jour 5 — Rhythmic Factory

- Type : graphe d'états implicite ; parcours en largeur (BFS) sur les valeurs d'un écran.
- Le micro-ondes « fancy » part de 0. Boutons : `[A]` ajoute les chiffres de A (0 → A),
  `[*A]`, `[/A]` (division entière), `[A->B]` remplace chaque A par B dans les chiffres,
  `[oct]` réécrit la valeur en octal, `[bksp]` efface le dernier chiffre (1 chiffre → 0).
- Input : une seule ligne de 9 boutons (non publiée : c'est tout l'input).
- Partie 1 : somme des valeurs distinctes atteignables en au plus 3 pressions → **24395**
  (84 valeurs, la plus grande 999). Exemple de l'énoncé : 4268.
- Partie 2 : toutes les valeurs atteignables ; l'écran a au plus 4 chiffres et un bouton qui
  ferait dépasser 9999 ne fait rien → **41656435** (8 933 valeurs sur 10 000, 12 couches de BFS
  après 0). Exemple : 35332647.

## Candidates de la nuit (course A/B)

- `solve_a.py` (python3) : P1 BFS par couches (ensembles), P2 BFS fermé avec une file, une
  pression qui dépasse 9999 laisse la valeur. **Gagnante des deux courses, soumise** (0,02 s et
  0,04 s de calcul ; ★1 à T+14 s, ★2 à T+22 s).
- `solve_b.py` (pypy3) : P1 DFS récursif sur toutes les suites de ≤ 3 boutons ; P2 point fixe
  sur un tableau de 10 000 booléens (on rebalaie 0..9999 tant que quelque chose change).
  A concordé les deux fois (0,11 s et 0,28 s, démarrage de pypy compris).
- Les deux partagent `press` (même lecture de l'énoncé) : elles se jugent sur le parcours, pas sur
  la sémantique des boutons. D'où les vérifications ci-dessous.

## Révision critique (phase B)

1. *L'état est-il juste la valeur ?* Oui : chaque bouton est une fonction de la valeur affichée
   seulement (pas d'historique, pas de mode). L'ensemble atteignable est donc la fermeture de {0}
   par les boutons : un BFS (ou n'importe quel parcours) est exact. Pour P2, ≤ 10 000 sommets.
2. *Partie 1 : plafond ou pas ?* L'énoncé ne met la limite de 4 chiffres qu'en partie 2. A et B
   n'en mettent pas en P1. Sur cet input la question ne compte pas (maximum 999), et l'ensemble
   de P1 = les couches 0 à 3 du BFS de P2 (1 + 3 + 14 + 66 = 84 valeurs).
3. *« Ne fait rien » au-delà de 9999.* Rester sur v n'ajoute aucune valeur : ignorer l'arête
   (best.py, ports) ou poser w = v (solve_a) donnent le même ensemble.
4. *Point d'attention : zéros de tête et `int()`.* `[A->B]` est fait en texte puis relu par
   `int()` : si B = 0 remplaçait le premier chiffre (`[1->0]` sur 12 → « 02 »), on lirait 2.
   L'énoncé ne dit pas si l'écran garderait « 02 » (et compterait 2 chiffres pour la limite).
   **Sur notre input, la question ne se pose pas** : ses deux boutons de remplacement n'écrivent
   jamais de 0 ; vérifié sur les 10 000 valeurs : 0 remplacement à zéro de tête. `[bksp]` =
   `v // 10`, conforme à l'énoncé (26 → 2 → 0 → 0). `[0->8]` sur 0 donne 8 (énoncé) : `str(0)`
   = « 0 » → « 8 », correct. `[oct]` : `int(oct(v)[2:])`, conforme (123 → 173 → 255).
5. *Plus rapide en Python ?* `best.py` « compile » chaque bouton une fois en fermeture (au lieu
   de redécouper la chaîne à chaque pression), BFS P2 avec un `bytearray` de 10 000 cases et une
   liste qui sert de file. Mesuré dans le même processus (min de 7, CPython 3.13) :

   | Candidate | P1 | P2 |
   |---|---|---|
   | `best.py` (fermetures + bytearray) | 0,02 ms | **7,3 ms** |
   | `solve_a.py` (soumise : `press` à chaîne + set + deque) | 0,03 ms | 13,8 ms |
   | `solve_b.py` sous CPython (DFS + point fixe à balayages) | 0,13 ms | 46,6 ms |

   Le point fixe de B rebalaie 0..9999 jusqu'à stabilité (plusieurs passes) ; le BFS ne voit
   chaque valeur qu'une fois. Le reste du temps, c'est `str`/`int` dans `[A->B]` et `[oct]`.
6. *Preuve.* 1 500 jeux de boutons aléatoires (1 à 9 boutons de tous les types, remplacements
   0..9 → 1..9) : `best` = `solve_a` sur les deux parties, et = `solve_b` sur 300 d'entre eux.
   Puis 150 fichiers aléatoires (ajouts à plusieurs chiffres, `[*0]`, remplacements → 0 compris)
   passés aux 7 ports et aux 3 « mauvais outils » : aucun écart.

`best.py` = la révisée (même algorithme que la soumise A, plus rapide). Les candidates restent
à côté. Les ports calculent les boutons en entier, chiffre par chiffre (div/mod 10, ou 8), et
limitent `[A->B]` à un chiffre de chaque côté ; `best.py`, SQL, awk et jq gardent la version texte.
