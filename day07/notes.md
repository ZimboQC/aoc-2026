# Jour 7 — Lava Flows

- Type : système linéaire ; des lieux 2D nommés, reliés par trois sortes d'instructions.
  `N is at x,y` (position donnée), `N is dx,dy from S` (décalage depuis S), `N is between A and B`
  (milieu exact de A et B).
- Input : 795 lignes (122 « at », 332 « from », 341 « between »), 893 noms (lettres A–Z, ≤ 6).
  183 noms sont définis plusieurs fois (jusqu'à 3 fois), 295 noms cités ne sont jamais définis.
  Toutes les définitions sont cohérentes entre elles (aucune contradiction).
- Partie 1 : coordonnées de `SHOVEL` → **16535,17531**. Exemple : 10185,13797.
- Partie 2 : coordonnées de `X` → **13630,11827**. X n'est **jamais défini** : il n'apparaît que
  dans `FRJKTS is -112,-25 from X`. Or FRJKTS est aussi `-112,-25 from JCKFKF` : X = JCKFKF, qui
  n'est fixé que par le système entier. x et y sont deux systèmes indépendants, mêmes coefficients.

## La nuit

- **Partie 1 — mode solo** (garde-fous OK : exemple vérifié, réponse plausible, extraction fiable).
  `solve_a.py` : évaluation récursive mémoïsée de SHOVEL (en `Fraction`), chaque nom pris dans sa
  *dernière* définition. 0,03 s. ★1 à 00:00:14,451 (heure de Toronto), **14 s après minuit**, 1 essai.
- **Partie 2 — repli en course A/B.** A et B lancés ensemble :
  - A (`solve_a.py`, propagation « une seule inconnue par équation ») : **KeyError 'X'** en 0,04 s.
    La propagation s'arrête avec 316 lieux connus sur 612 déterminés ; X n'y est pas.
  - B (`solve_b.py`, élimination de Gauss–Jordan exacte en `Fraction` sur toutes les équations) :
    13630,11827 en 0,07 s. Seul solveur valide → soumis.
  - ★2 à 00:00:56,704, **56 s après minuit**, 1 essai.

### Pourquoi la propagation échoue

Elle ne sait résoudre qu'une équation à **une** inconnue. Au bout de 17 vagues (122 « at », puis
68, 41, 30… jusqu'à 1 lieu par vague — la 16e pose la pelle), toutes les équations restantes ont
au moins deux inconnues. Pour X : `FRJKTS − X = (−112,−25)` a deux inconnues, et FRJKTS n'est
fixé que par la combinaison de plusieurs « between » (ex. deux milieux de la même paire A, B :
`M is between A and B` + `F is between A and B` ⇒ F = M sans connaître A ni B). Il faut combiner
des équations : c'est exactement ce que fait une élimination. Après coup, `solve_a.py` part 2 est
corrigée : même propagation, puis **moindres carrés numpy** sur le reste, et contrôle par SVD que la
composante de X dans le noyau est nulle (X déterminé) avant d'arrondir. Indépendante de solve_b
(flottants + SVD contre élimination exacte), elle redonne 13630,11827.

## Solution finale : `best.py`

1. Les deux sortes d'équations à deux termes (« at » = différence avec une origine `@`, « from »)
   passent dans un **union-find pondéré** : lieu = racine + décalage entier. 893 noms → 440 classes.
   Une définition répétée qui contredit la précédente lève une erreur.
2. Les 341 « between » s'écrivent `2N − A − B = 0` (aucune fraction dans les équations : les
   milieux ne posent plus de problème) puis sur les racines. **Gauss–Jordan exact** (`Fraction`,
   lignes creuses), deux seconds membres (x, y) : rang 341 sur 439 inconnues → 98 degrés de liberté.
3. Un lieu est déterminé si sa racine est l'origine, ou un pivot dont la ligne réduite ne touche
   aucune variable libre ; sinon `?`. 612 lieux déterminés sur 893, dont SHOVEL et X. On vérifie
   que les deux réponses sont entières.

| Candidate (CPython 3.13, min de 7, même processus) | P1 | P2 |
|---|---|---|
| `best.py` (lecture + union-find + Gauss, les deux parties) | 11,7 ms en tout | (compris) |
| `solve_a.py` (P1 soumise ; P2 corrigée après coup) | 0,49 ms | 179 ms (numpy, SVD multi-cœur) |
| `solve_b.py` (P2 soumise : Gauss exact sur les 893 noms) | 46 ms | 46 ms |

## Révision critique (passe adversariale)

1. *Définitions multiples.* `solve_a.py` P1 garde la dernière définition de chaque nom (le
   dictionnaire écrase). Juste ici parce que toutes les définitions sont cohérentes ; `best.py` garde
   chaque définition comme une équation et vérifie la cohérence (union-find et lignes nulles).
2. *Milieux.* Écrire `2N = A + B` évite toute division dans les données ; les seules divisions sont
   celles des pivots, exactes en `Fraction` (et dans Z/p pour les ports). Réponses entières vérifiées.
3. *Détermination.* « Résolu » ne veut pas dire « déterminé » : le système a 98 degrés de liberté.
   `best.py` refuse une valeur qui dépend d'une variable libre (`?`). solve_b le vérifie aussi
   (`assert pr == {target: 1}`), solve_a par la SVD.
4. *Ports en arithmétique modulaire.* Exacte dans Z/p ; identique à la vraie valeur puisque celle-ci
   est entière et |v| ≪ p/2. Risque : un pivot multiple de p. Contrôlé par le fuzz et par l'awk, qui
   utilise un autre premier (94 906 249, car awk n'a que des doubles : P² + 2P < 2⁵³).
5. *Coût.* L'élimination est très creuse : 6 760 mises à jour de coefficients seulement sur l'input
   (compté dans une copie instrumentée du port C). Dans les ports, le temps va surtout à la mise à
   zéro et au balayage de la matrice dense 341 × 441 (1,2 Mo), pas à l'arithmétique.
6. *Preuve par l'aléatoire.* `tests/gen.py` tire des lieux vrais au hasard et écrit des instructions
   du même genre (noms répétés, noms jamais définis, milieux entiers, X seulement cité).
   `tests/fuzz.sh` compare best.py, le juge solve_b (« ? » si indéterminé) et la vérité : 120 fichiers
   passés aux 7 ports (X déterminé dans 24), 60 à SQL et awk (15) : 0 écart.
7. *Un cas où la propagation bloque.* `tests/mini.txt` (fait maison, publiable) : X n'y est fixé
   que par deux milieux de la même paire inconnue. Attendu 15,25 puis 23,25 ; vérifié partout.

`best.py` = révision (union-find + Gauss sur le système réduit, au lieu de Gauss sur les 893 noms).
Les candidates restent à côté.
