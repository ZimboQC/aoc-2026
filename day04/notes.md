# Jour 4 — Perilous Pier

- Type : chaînes ; plus petite période d'un mot avec jokers (« ? »).
- Input : 4 047 lignes de 2 à 8 caractères (r, o, y, g, b, v, ?), 20 000 caractères en tout,
  dont 13 245 « ? » (66 %) et 6 755 couleurs connues.
- Partie 1 : somme des périodes minimales des lignes. Partie 2 : période minimale de la
  concaténation (on enlève les sauts de ligne).
- Réponses : 8064 et 1640. Exemples : example.txt → 16 (P1 de l'énoncé) et 29 (P2 calculée) ;
  example-p2.txt → 31 (P1 calculée) et 16 (P2 de l'énoncé).

## Candidates de la nuit (soumission)

- `sol_a.py` : P1 par classes de résidus (set des couleurs connues de s[r::p]). **Soumise (P1).**
- `sol_b.py` : P1 en force brute : on construit les instructions, on imprime, on compare.
- `sol2_a.py` : P2, test direct de chaque période avec arrêt au premier conflit. **Soumise (P2).**
- `sol2_b.py` : P2, différences « interdites » d par corrélation FFT (numpy) : d est interdite
  s'il existe i avec s[i], s[i+d] connues et différentes ; p marche ssi aucun multiple de p
  n'est interdit. Le plus petit p sans multiple interdit.
- Consensus : P1 8064 (sol_a = sol_b), P2 1640 (sol2_a = sol2_b). Une soumission par partie.

## Révision critique (phase B)

1. *Le modèle est-il exact ?* L'imprimante produit s'[i] = ins[i mod p]. Une liste de p instructions
   convient ssi chaque colonne r (positions r, r+p, …) n'a qu'une couleur connue : on met cette
   couleur dans ins[r] (n'importe laquelle si la colonne est toute en « ? »). C'est une
   équivalence, donc la plus petite telle p est le minimum demandé. p = n marche toujours.
2. *Monotonie ?* Non : si p marche, 2p marche aussi, mais p peut échouer et p+1 marcher. Il faut
   donc tester les p dans l'ordre (pas de recherche dichotomique). Toutes les candidates le font.
3. *Les « ? » qui terminent une ligne et la colonne vide ?* Une ligne toute en « ? » coûte 1
   (énoncé : `???` → 1) ; c'est bien ce que donne p = 1 (colonne sans couleur connue = cohérente).
4. *Plus rapide en Python ?* La colonne r de la période p, c'est la tranche `s[r::p]`, faite en C.
   `replace("?", "")` puis `col.count(col[0]) == len(col)` teste la cohérence sans boucle Python.
   Arrêt à la première colonne incohérente. Mesuré dans le même processus (min de 7) :

   | Candidate | Partie | Temps |
   |---|---|---|
   | `best.py` (tranches + replace/count) | P1 + P2 | 4,9 ms (P1 2,0 ms, P2 2,5 ms) |
   | `sol_a.py` (set par tranche) | P1 | 4,1 ms |
   | `sol_b.py` (force brute) | P1 | 10,6 ms |
   | `sol2_a.py` (boucle Python sur tous les caractères) | P2 | 42,0 ms |
   | `sol2_b.py` (FFT numpy, sans l'import) | P2 | 31,7 ms |

5. *Complexité.* Test direct : au pire O(n × réponse) (si chaque mauvaise période n'échoue qu'à la
   fin). Ici, presque toutes les mauvaises périodes échouent dans la colonne 0 : environ
   1 640 tranches de n/p caractères, quelques millions d'opérations en C. La FFT garantit
   O(30 · n log n) quoi qu'il arrive, mais coûte plus cher sur cet input et demande numpy.
6. *Preuve.* 3 000 chaînes aléatoires (longueur 1 à 60, 1 à 6 couleurs, densité de « ? »
   variable, la moitié avec une période plantée) : `best.period` = force brute qui construit et
   imprime le code-barres ; 500 d'entre elles aussi contre la FFT. Aucun écart.
   `best.py` refuse un caractère hors de `roygbv?`.

`best.py` = la révisée (une fonction `period` pour les deux parties). Les soumises restent à côté.
