# Jour 10 — Icy Expanse

- Type : plus courts chemins de plusieurs robots dans des labyrinthes (partie 1 : un robot à la fois ;
  partie 2 : une même instruction pour tous, donc une recherche sur l'état joint).
- Input : 5 régions séparées par une ligne vide, 95 lignes. Chaque région est une rangée de labyrinthes
  parfaits (arbres) séparés par des murs, **un robot `@` et un abri `S` par labyrinthe** :

  | Région | Taille (lignes × colonnes) | Robots | Cases par labyrinthe | Partie 1 | Partie 2 |
  |---|---|---|---|---|---|
  | 1 | 9 × 33 | 4 | 31 | 56 | 29 |
  | 2 | 7 × 73 | 12 | 17 | 112 | 25 |
  | 3 | 9 × 41 | 5 | 31 | 96 | 37 |
  | 4 | 17 × 49 | 3 | 127 | 148 | 83 |
  | 5 | 49 × 97 | 2 | 1 151 | 644 | 493 |

  Produits : 56 × 112 × 96 × 148 × 644 = 57 388 498 944 ; 29 × 25 × 37 × 83 × 493 = 1 097 652 175.
- Règles : un robot ne marche que sur `.`, `@` ou `S`, jamais sur `#` ; deux robots ne partagent pas une case
  (inutile ici : chaque robot vit dans son propre labyrinthe, séparé des autres par des murs).
- Partie 1 : instructions données à UN robot ; coût = longueur du plus court chemin du robot à un abri,
  avec affectation robots → abris distincts de coût minimal. Ici un seul abri par labyrinthe : la partie 1 est
  la somme de 2 à 12 distances BFS par région, puis le produit sur les régions.
- Partie 2 : mode diffusion. Une instruction (haut, bas, gauche, droite) s'applique à TOUS les robots de la
  région ; un robot bloqué par un `#` ne bouge pas. Il faut le plus petit nombre d'instructions qui met chaque
  robot sur un abri en même temps (un robot déjà à l'abri y reste tant que l'instruction ne le fait pas sortir).

## Approche (best.py)

- **Compartiments.** Chaque robot est dans sa composante connexe (BFS depuis le robot) ; on numérote ses cases
  (case 0 = départ) et on précalcule `T[d][i]` = la case atteinte depuis `i` dans la direction `d` (`i` si un
  mur bloque). Les compartiments ne se touchent pas : aucun robot n'en gêne un autre.
- **Partie 1** : distances BFS robot → abris, puis programmation dynamique sur les masques d'abris
  (général, mais ici trivial : un abri par robot).
- **Partie 2** : un état = la position de tous les robots (entier en base mixte), une arête = une des 4 directions
  appliquée à tous. **A\*** avec une heuristique de « base de motifs » :
  - motifs à 1 robot : distance de labyrinthe jusqu'à l'abri le plus proche ;
  - motifs à 2 robots (si |Ca| × |Cb| ≤ 1000) : **distance exacte** de la paire jusqu'au but, par itération de
    valeur sur le produit des deux compartiments (D = 1 + min_d D∘T_d) ;
  - h = le max des motifs. Chaque motif est la distance exacte dans une abstraction du problème (on ignore
    les autres robots), donc h est admissible et cohérente, comme leur max : A\* est optimal dès qu'il retire
    un état de h = 0, et un état n'est jamais rouvert. File par seaux de f, dernier entré premier sorti à f égal.
  - Les robots identiques (même forme, même position relative, même abri) bougent pareil : on n'en garde qu'un.
    Aucun doublon ici, mais c'est gratuit.

## Pourquoi les premières candidates de la nuit étaient trop lentes

Le journal (`run-log.md`) montre : à 00:00:40 les deux solveurs partent sur la partie 2 ; le solveur B est
**tué à 373 s** (code 137, plus de mémoire probable), A est réécrit deux fois (00:07 puis 00:11), puis B, A
finissent en 4,5 s et 7,5 s à 00:11:49 : ★2 à 00:11:53. Le code des premiers essais n'est pas conservé (le
gabarit `go` remplace le bloc à chaque lancement), mais les chiffres ci-dessous, recalculés sur l'input, expliquent
le décrochage : l'espace des états joints est énorme, et une heuristique faible n'y change presque rien.

| Région | Robots | États joints atteignables (largeur d'abord) | États générés, h = distance seule | États générés, h + paires (best.py) |
|---|---|---|---|---|
| 1 | 4 | 496 503 | 5 489 | **294** |
| 2 | 12 | 4 709 173 | 82 279 | **996** |
| 3 | 5 | 3 469 710 | 46 183 | **399** |
| 4 | 3 | 1 539 861 | 76 641 | 76 641 (127² > 1000 : pas de paires) |
| 5 | 2 | 912 167 | 134 141 | 134 141 (1 151² > 1000 : pas de paires) |

Une recherche sans bonne heuristique (par exemple une BFS sur les tuples de positions, ou A\* avec la seule
distance de chaque robot) stocke des millions de tuples Python (environ 1,2 Gio estimé pour la région 2 : 4,7 M de tuples de 12 entiers + dictionnaire), d'où, probablement, le kill par
manque de mémoire. Ce qui a débloqué la partie 2 : **la distance exacte de chaque paire de robots** (tables de
≤ 1000 cas, calculées en une fraction de seconde), qui divise le nombre d'états par 18 à 83 sur les petites
régions. Les deux candidates finales (`solve_a.py` : motifs de 3 robots ; `solve_b.py` : motifs de 2 robots)
suivent ce principe ; best.py en est la version propre, qui calcule aussi la partie 1 et s'arrête dès la première
solution : ~0,55 s (python3) pour les deux parties, contre 4,5 à 7,5 s pour les candidates.

## Vérifications

1. *Exemple de l'énoncé* : 48384 (28 × 36 × 48) et 11424 (21 × 16 × 34), les deux par tous les ports.
2. *Réponses de l'input* : acceptées par le site à la première tentative, 57388498944 puis 1097652175.
3. *Force brute indépendante* (`tests/check_cross.py`) : permutations d'abris + BFS de tous les états joints sans
   heuristique, sur 40 entrées aléatoires (`tests/brute.py` : la même force brute, en script autonome) (`tests/gen.py`) : best.py donne les mêmes produits. Même contrôle de
   `solve_a.py` et de `solve_b.py` sur 15 entrées.
4. *Fuzz* (`tests/fuzz.sh 100`) : 7 ports + awk contre best.py (deux parties) et SQL (partie 1) sur 100 entrées
   aléatoires (1 à 3 régions, 1 à 5 labyrinthes parfaits, 1 ou 2 abris) : 0 écart.
5. **Bogue trouvé par le fuzz dans les 7 ports** : une impasse dans l'abstraction d'une paire (aucun but atteignable
   pour ces deux robots seuls) donne h = 2²⁹ ; les ports plaçaient alors l'état dans un seau de f = 2²⁹ et
   **s'arrêtaient sur un débordement** (seaux : 16 384 en C/Rust/Go/Java/JS/asm, 8 192 en COBOL). Sur l'input, aucun
   état n'est une impasse ; sur 3 entrées aléatoires sur 100, si. Correction : un f ≥ NB est une impasse, on abandonne
   l'état (exact : il ne mène jamais au but). best.py (dictionnaire) et l'awk (tableaux associatifs) n'avaient pas ce défaut.
6. *Candidate B réparée* : `solve_b.py` (partie 1, algorithme hongrois de scipy) plantait en rejouant le fichier
   après coup : le `parse` du bloc de la partie 2 remplace celui de la partie 1 (liste de lignes au lieu de texte).
   Le bloc 1 convertit maintenant la liste en texte. Le code soumis dans la nuit n'est pas touché pour le reste.
7. *Entiers.* Les réponses (5,7·10¹⁰ et 1,1·10⁹) dépassent 32 bits : 64 bits partout (`PIC S9(18) COMP-5`). Les
   états joints (jusqu'à 17¹² ≈ 5,8·10¹⁴) restent sous 2⁵³ : JavaScript et awk, en doubles, restent exacts.

## SQL : pourquoi seulement la partie 1

Le SQL (`wrong-tool/solve.sql`) fait la partie 1 en SQL pur, comme le jour 9. Pour la partie 2, j'ai essayé un
A\* dans une CTE récursive à file triée (`ORDER BY f, g DESC`, un état = le texte des cases des robots, successeurs
par sous-requêtes corrélées, h = distance seule) : correct mais beaucoup trop lent, à cause des millions d'états
sans liste fermée (la CTE ne peut pas relire sa propre table). Mesuré : région 1 en 4 s, région 3 en 51 s, région 2
(12 robots) en 6 min, et la région 5 aurait demandé ~4 millions de lignes. Abandonné : l'awk fait les deux parties.
