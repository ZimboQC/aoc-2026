# Jour 2 — Fulminating Farmland

- Type : simulation sur un ruban cyclique de 6 couleurs (« roygbv »), puis glouton.
- Input : une seule ligne de 917 lettres (918 octets avec le saut de ligne) ; aucune lettre `g`.
  Comptes : b 222, o 191, v 180, y 167, r 157.
- Partie 1 : distance d'un pas = ((t − pos − 1) mod 6) + 1 (de 1 à 6 ; même couleur = 6).
- Partie 2 : à chaque pas, l'instruction restante qui fait le plus long saut (d = 6, 5, …, 1).
  Seuls les compteurs par couleur comptent, pas l'ordre du programme.

## Candidates de la nuit (soumission)

- `sol_a.py` : modulo pour P1, glouton pas à pas sur 6 compteurs pour P2 (O(6n)). **Soumise.**
- `sol_b.py` : P1 en marchant case par case sur le ruban.
- `sol2_b.py` : P2 en force brute O(n²) : à chaque pas, on essaie chaque instruction restante.
- Consensus : P1 3341 (sol_a = sol_b), P2 5497 (sol_a = sol2_b). Une seule soumission par partie.

## Révision critique de la gagnante (phase B)

Questions posées à `sol_a.py`, et réponses :

1. *Le glouton pas à pas est-il nécessaire ?* Non. Tant qu'il reste la couleur courante, le meilleur
   saut est 6 (on retombe sur la même couleur) : le glouton vide donc **toute** la couleur courante
   d'un coup avant de bouger. Il saute ensuite vers la couleur restante la plus loin, c.-à-d. celle
   qui *précède* sur le cycle, et ne revient jamais à une couleur vidée. Au plus 6 transitions :
   `best.py` fait la partie 2 en O(1) après le comptage (2,75 µs contre 78,6 µs en Python).
2. *Forme close ?* Oui, conséquence du point 1 : le robot recule r → v → b → g → y → o en sautant les
   couleurs absentes. Les reculs totalisent 6 − m, où m = plus petit indice de couleur présente autre
   que r. Donc **P2 = 6n − (6 − m)**, ou 6n si le programme n'a que des r.
   Input : n = 917, m = 1 (o) → 5502 − 5 = 5497 ✔. Le pipeline Unix l'utilise.
3. *Entrées imprévues ?* `sol_a.py` plante (`ValueError`) sur une lettre inconnue et suppose une seule
   ligne. `best.py` ignore les blancs (plusieurs lignes acceptées) et refuse explicitement une
   couleur inconnue avec un message clair.
4. *Égalités ?* Aucune : chaque distance d de 1 à 6 désigne une seule couleur, (pos + d) mod 6.
   Le réordonnancement glouton est donc unique.
5. *Prouvé comment ?* 8 exemples de l'énoncé (4 réponses P1 et 4 réponses P2 données) + 3 000
   programmes aléatoires (alphabets complets et partiels, 1 à 40 lettres) : `best.py`, `sol_a.py`,
   la simulation `sol_b.py` et la force brute `sol2_b.py` concordent partout. Cas limite `rrrr` → 24 / 24.
