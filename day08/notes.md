# Jour 8 — Word Pass

- Type : chaîne auto-générée ; trouver des lettres à des positions gigantesques sans la construire.
- Input : 3 lignes. Un seed de 8 lettres, un départ (4 chiffres) et une longueur (16).
- Règle : à l'étape k (k = 1, 2, …), les k lettres qui commencent à la k-ième (index 0 : `s[k-1:2k-1]`)
  sont recopiées **à l'envers** au bout de la chaîne. Après l'étape k, la longueur est
  T(k) = L0 + k(k+1)/2.
- Partie 1 : mot de passe = lettres [départ−1, départ−1+longueur). Il faut 51 étapes (1 334 lettres) :
  simulation directe, instantanée.
- Partie 2 : même chose avec départ + 100 000 000 000 000. Il faudrait 14 142 136 étapes et une chaîne
  de 1,0e14 lettres (≈ 100 To à 1 octet par lettre) : simulation impossible.

## Approche (best.py)

La lettre d'index p ≥ L0 a été écrite par l'étape k = le plus petit k tel que T(k) > p, à la place
j = p − T(k−1) de son bloc. Comme le bloc est la copie inversée de `s[k-1 .. 2k-2]`, c'est la même
lettre que celle d'index **(k−1) + (k−1−j) = 2k−2−j**. On remplace p par cet index et on recommence
jusqu'à p < L0 : la lettre est `seed[p]`.

- k exact sans boucle : avec q = p − L0, m = ⌊(isqrt(8q+1) − 1)/2⌋ est le plus grand m tel que
  m(m+1)/2 ≤ q, et k = m + 1.
- Terminaison : la source 2k−2−j ≤ 2k−2 < T(k−1) ≤ p, donc p diminue strictement. Mieux : p ≈ k²/2,
  la source ≈ 2k ≈ √(8p). 1e14 → 26 533 161 → 13 385 → 315 → 41 → 9 → 2 : **5 ou 6 sauts par lettre**
  sur l'input (16 lettres), 3 ou 4 en partie 1.
- La partie 1 utilise la même remontée (aucune chaîne construite) : un seul code pour les deux parties.

## Course de la nuit

- Partie 1 (mode solo, confiance haute) : `solve_a.py` construit la chaîne jusqu'à la longueur voulue.
  Soumise par A seul, juste.
- Partie 2 : l'exemple de la partie 2 (`100000000000060` → `edebcaac`) n'est pas introduit par
  « For example » : **confiance d'extraction moyenne**, donc pas de mode solo, **repli en course A/B**.
  - A : remontée avec `isqrt` (plus deux boucles de correction ±1, inutiles avec isqrt exacte mais
    sans danger).
  - B : remontée avec une recherche binaire de k (doublement, puis dichotomie sur T(k) > p) :
    même idée, autre calcul de k, donc indépendant sur le point délicat (le bon k, les bornes, le j).
  - A et B concordent (`frwhsgfdqfrwgsdh`) en 0,03 s ; A soumis, juste. Pourquoi le repli valait la
    peine : un décalage d'une unité sur k ou sur j donne un mot de passe plausible mais faux, et
    seul l'exemple (une seule position) le contrôlait.

| Candidate (CPython 3.13, min de 7 × 200 appels, même processus) | P1 | P2 |
|---|---|---|
| `best.py` (remontée isqrt, les deux parties) | 8,3 µs | 24,6 µs les deux parties |
| `solve_a.py` (P1 simulation, P2 isqrt) | 10,5 µs | 22,1 µs |
| `solve_b.py` (P2 recherche binaire) | — | 172,5 µs |

## Révision critique (passe adversariale)

1. *Index.* « Password start » est 1-indexé (`60th letter`) : index 0 = départ − 1. Contrôlé par
   l'exemple des deux parties.
2. *La règle est-elle bien lue ?* L'étape k lit `s[k-1:2k-1]` dans la chaîne **d'avant** l'étape ; ces
   lettres existent toujours (2k−1 ≤ T(k−1) dès que L0 ≥ 2 ; avec L0 = 1, l'étape 2 lirait au-delà
   de la fin). Ici L0 = 8.
3. *Preuve de la remontée.* `tests/check_descent.py` construit vraiment la chaîne (simulation directe)
   et compare **chaque** index : l'exemple de l'énoncé (les 71 lettres de l'étape 11), 200 seeds
   aléatoires × 20 000 index, et 3 seeds × 3 000 000 index : 13 millions de lettres identiques.
4. *Entiers.* p ≤ ~1,0e14, 8q+1 ≤ ~8e14, k(k−1) ≤ ~2e14 : tout tient dans 64 bits signés, et même
   sous 2⁵³ (JavaScript et awk en doubles restent exacts). COBOL : `PIC S9(18) COMP-5`.
5. *Racine flottante.* Dans les ports, `sqrt` en double peut se tromper d'une unité près d'un carré
   parfait : chaque port corrige par deux boucles ±1 (le COBOL fait une recherche binaire entière,
   l'awk et le SQL corrigent aussi).
6. *Fuzz.* `tests/gen.py` + `tests/fuzz.sh` : 100 inputs aléatoires (seed 2–20 lettres, départ
   1–10⁶, longueur 1–40) passés aux 7 ports, au SQL et à l'awk contre `best.py` : 0 écart.
7. *Coût réel.* ~6 tours de boucle × 32 lettres : le calcul prend ~1 µs en C. Tout le reste (démarrage
   du processus, lecture du fichier) domine le temps mesuré au processus complet.

`best.py` = révision : la même remontée pour les deux parties, plus de chaîne construite, k exact.
Les candidates de la nuit restent à côté.
