# Jour 3 — Foggy Forest

- Type : géométrie sur grille ; compter les carrés dont les 4 coins sont des arbres.
- Input : carte 141 × 141 (`#` arbre, `.` sol), 1 235 arbres, 20 022 octets.
- Partie 1 : carrés alignés sur la grille. Partie 2 : carrés à n'importe quelle rotation.
- Réponses : 275 et 906 (275 alignés + 631 tournés).

## Candidates de la nuit (soumission)

- `sol_a.py` : P1 par paires d'arbres d'une même rangée (côté d), puis les deux coins d rangées
  plus bas. **Soumise pour la partie 1.**
- `sol_b.py` : P1 en force brute, coin haut-gauche × taille.
- `sol2_a.py` : P2 par paires ordonnées (p, q), v = q − p canonique (a > 0, b ≥ 0), coins
  q + rot(v) et p + rot(v) cherchés dans un set. **Soumise pour la partie 2.**
- `sol2_b.py` : P2 par diagonales : chaque paire non ordonnée vue comme diagonale, les deux autres
  coins = centre ± demi-diagonale tournée (test de parité), total / 2.
- Consensus : P1 275 (sol_a = sol_b), P2 906 (sol2_a = sol2_b). Une soumission par partie.

## Révision critique (phase B)

1. *Chaque carré est-il compté une seule fois dans sol2_a ?* Oui. Les 4 vecteurs d'arête d'un carré
   (parcouru dans un sens fixe) sont v, rot(v), −v, −rot(v) : des quarts de tour successifs. Les
   quatre quadrants « a > 0, b ≥ 0 », « a ≤ 0, b > 0 », « a < 0, b ≤ 0 », « a ≥ 0, b < 0 » partitionnent
   le plan privé de l'origine, et le quart de tour envoie chacun sur le suivant : exactement un des
   quatre vecteurs est canonique. Le coin de départ p est alors unique aussi.
2. *La partie 1 est-elle un cas particulier ?* Oui : un carré aligné a des arêtes (a, 0) et (0, a) ;
   son vecteur canonique est (a, 0). Donc P1 = nombre de carrés dont le vecteur canonique a b = 0.
   Une seule énumération donne les deux réponses.
3. *Plus rapide en Python ?* Au lieu des 762 000 paires (170 ms), on énumère les vecteurs (a, b) avec
   a + b < 141 (≈ 10 000) et on compte tous les coins p d'un coup avec un bitset : la carte est un
   seul entier Python, une rangée = 141 bits utiles + 141 bits de marge à zéro, pour qu'un décalage
   de colonne de −140 à +140 ne déborde jamais sur la rangée voisine. Compte(v) =
   popcount(G & G≫v & G≫(v+r) & G≫r). `best.py` : 29 ms pour les deux parties (5,7 × moins que
   sol2_a). Pour la partie 1 seule, sol_a (1 ms) reste plus rapide : best.py ne gagne que parce
   que la partie 2 domine.
4. *Entrées imprévues ?* best.py accepte des rangées de longueurs différentes (complétées par du
   sol), ignore les lignes vides et `\r`, refuse un caractère autre que `#` et `.`.
5. *Prouvé comment ?* Les 18 cartes d'exemple de l'énoncé (10 + 8, réponses données pour une partie ;
   l'autre partie calculée par trois méthodes indépendantes) ; 1 500 grilles aléatoires (1 à 12 de
   côté, rectangulaires, densités variées) contre une énumération naïve qui déduplique les carrés
   par leur ensemble de 4 coins ; 200 d'entre elles aussi contre sol_a, sol_b, sol2_a et sol2_b.
   Tous les ports et les deux « mauvais outils » contre best.py sur 40 grilles aléatoires jusqu'à
   40 × 40 (avec et sans saut de ligne final) : aucune divergence.

## Piège rencontré en phase B

- Le port awk a d'abord donné 273 / 894. Cause : la variable de rangée `h` n'était pas initialisée,
  donc la rangée 0 avait des clés `",c"` au lieu de `"0,c"` (chaîne vide), et ses arbres étaient
  introuvables. Les exemples l'ont attrapé tout de suite (0 au lieu de 1). Corrigé par
  `BEGIN { h = t = 0 }`.
