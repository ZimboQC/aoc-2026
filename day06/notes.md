# Jour 6 — Obscured Airfield

- Type : graphe ; reconstruire une grille carrée à partir de sa seule liste d'adjacence.
- Input : 1 579 lignes `id-voisin,voisin,…` (arêtes non orientées, chacune écrite une seule fois).
  1 681 lumières = grille **41 × 41**, 3 280 fils. Les ID vont de 1 à 2026, avec des trous.
  Degrés : 4 coins de degré 2, 156 bords de degré 3, 1 521 intérieurs de degré 4.
- Partie 1 : l'ID de la lumière au centre exact de la grille → **1072**. Exemple (3 × 3) : 6.
- Partie 2 : tourner / retourner la grille (pas de 1 entre voisins) puis la translater pour que
  1, 2, 3 tombent en (47,30), (29,59), (56,35) ; coordonnées de la lumière 2026 → **31,38**.
  Exemple : 1→(11,20), 2→(10,22), 3→(12,20), lumière 7 → 12,22.

## La nuit (mode solo avec garde-fous)

- `solve_a.py` (python3), seul solveur lancé, soumis les deux fois dès que les garde-fous ont passé
  (exemple vérifié, réponse plausible, extraction fiable). **Pas de repli en course A/B.**
  - P1 : BFS depuis chaque nœud, garder celui d'excentricité minimale (le centre d'une grille
    impaire est l'unique nœud dont tous les autres sont à ≤ k−1). O(n²) : 0,88 s.
  - P2 : les 4 coins (degré 2) ; distances BFS depuis un coin c0 et le coin adjacent cA le plus
    proche (à distance w = k−1) ; x = (d0 − dA + w)/2, y = d0 − x ; puis essai des 8 matrices
    orthogonales entières, translation fixée par la lumière 1, contrôle par 2 et 3. 0,02 s.
- ★1 à T+13,7 s, ★2 à T+31,1 s (1 essai chacune, 0 refus).

## Juge indépendant (phase B) : `solve_b.py`

Écrit après coup, sans reprendre la logique de A (pas de BFS depuis chaque nœud, pas de coins pour
les coordonnées, pas de matrices) :

- P1 — **épluchage** : on retire d'un coup l'anneau extérieur (degré < 4 dans le graphe restant),
  puis on recommence ; 41 → 39 → … → 1 : le dernier nœud est le centre. 1,0 ms.
- P2 — **trilatération** : dans une grille, distance du graphe = distance de Manhattan. BFS depuis
  1, 2 et 3, puis pour chaque nœud les points entiers à la bonne distance des trois cibles. Seul,
  c'est ambigu (les « cercles » de Manhattan ont des côtés plats : 19 points possibles pour 2026,
  952 nœuds ambigus sur 1 681), d'où une **cohérence d'arc** : un candidat P de u ne survit que si
  chaque voisin de u garde un candidat à distance 1 de P. Tout se résout. 104 ms.
- Redonne **1072** et **31,38**. Les deux méthodes ne partagent que la lecture des lignes.

## Révision critique (passe adversariale)

1. *Est-ce vraiment une grille carrée pleine ?* 1 681 = 41², degrés 2/3/4 = 4/156/1 521 =
   4 / 4(k−2) / (k−2)², 3 280 = 2k(k−1) arêtes. Oui. k impair : le centre exact existe.
2. *Pas de 1 ?* L'énoncé dit seulement « même distance ». Vérifié : distances du graphe entre 1, 2
   et 3 = 47, 14, 51 = distances de Manhattan entre leurs cibles. L'échelle est bien 1.
3. *Unicité de l'orientation.* 1, 2, 3 ne sont pas alignés : une seule des 8 matrices convient
   (best.py et tous les ports le vérifient, et refusent deux réponses différentes).
4. *Coin de départ, rangée vs colonne.* N'importe quel coin et n'importe lequel de ses deux voisins
   donnent une grille valide ; les 8 matrices absorbent la différence. Testé : départ depuis le
   coin au plus grand ID (l'animation) → mêmes réponses. Avec le plus petit coin, la grille sort
   déjà dans la bonne orientation (matrice identité) : un hasard.
5. *Règle de la rangée 0.* Le suivant d'une case du bord est son voisin de degré < 4 autre que le
   précédent ; le voisin vers l'intérieur est de degré 4 dès que k ≥ 3. Pour les rangées suivantes,
   (r, j) est le seul voisin de (r−1, j) hors {(r−2, j), (r−1, j±1)} : chaque case est contrôlée.
6. *Arêtes en double / dans les deux sens.* L'input écrit chaque fil une fois ; tous les programmes
   ignorent un doublon. Testé sur une variante où chaque fil est écrit dans les deux sens.
7. *Complexité.* A : P1 en O(n²) (1 681 BFS, 0,84 s), P2 en O(n). best.py : une seule reconstruction
   O(n) pour les deux parties.

   | Candidate (CPython 3.13, min de 7, même processus) | P1 | P2 |
   |---|---|---|
   | `best.py` (lecture + dépliage + les deux parties) | 1,7 ms en tout | (compris) |
   | `solve_a.py` (soumise) | 843 ms | 2,3 ms |
   | `solve_b.py` (juge) | 1,0 ms | 104 ms |

   Dans best.py, la lecture des lignes prend à elle seule ~0,9 ms sur 1,7.
8. *Preuve par l'aléatoire.* 400 grilles aléatoires (k impair de 31 à 55, ID mélangés jusqu'à 6 000,
   orientation et translation au hasard, lignes et sens des fils mélangés, construites pour que
   1, 2, 3 tombent sur nos cibles) : best.py = vérité sur les 400 ; solve_b P1 sur 400, P2 sur 120 ;
   solve_a P2 sur 120, P1 sur 40. Puis 150 fichiers passés aux 7 ports, à SQL et à awk : 0 écart.

`best.py` = révision (même idée de coordonnées que A, mais une seule reconstruction de grille au
lieu de 1 681 BFS). Les candidates restent à côté.
