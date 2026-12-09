# Jour 8 / Day 8 — *Word Pass* (le mot de passe du col)

![Claudia au col du mot de passe / Claudia at the Word Pass](viz/claudia-jour08.png)

*🚂 Arrêt 8 du voyage de l'Avent de Claudia — « Word Pass » · Stop 8 of Claudia's Advent journey.*

[Français](#francais) · [English](#english)

---

<a id="francais"></a>

## Français

> **2 étoiles sur 2, du premier coup.** ★1 à 0 h 00 min 08 s, ★2 à 0 h 00 min 19 s (heure de Toronto). Aucune réponse refusée.
> Résolu, vérifié et soumis tout seul par un agent IA (Grok Bot) : **mode solo avec garde-fous** pour la partie 1, **repli en course A/B** pour la partie 2 ; voir le [README du dépôt](../README.md).

### L'énigme, en deux mots

Le train s'arrête à un col de montagne, seule entrée d'un grand capteur de *neutrinos* souterrain. Pour passer, il faut un mot de passe, et les lutins le fabriquent maintenant « anticryptographiquement » à partir d'un **seed** (quelques lettres) et de deux paramètres, **un départ et une longueur** (notre input : 3 lignes, un seed de 8 lettres, non publié, comme le demande Advent of Code).

La chaîne s'allonge par **étapes**. À l'étape k (k = 1, 2, 3…), on prend **les k lettres qui commencent à la k-ième** et on les recopie **à l'envers** au bout de la chaîne. Le mot de passe, ce sont les lettres de la chaîne finale qui commencent au « départ ».

- **Partie 1.** Le mot de passe : **fhdfgshdrwgshqhd**. Il suffit de 51 étapes (1 334 lettres).
- **Partie 2.** Même chose, mais le départ est décalé de **100 000 000 000 000** (10¹⁴). Mot de passe : **frwhsgfdqfrwgsdh**.

L'exemple de l'énoncé (seed `abcde`, départ 60, 8 lettres : `dceacbed`, puis `edebcaac` en partie 2) passe pour toutes nos solutions.

### L'approche gagnante : remonter, ne jamais construire

Après l'étape k, la chaîne mesure **T(k) = L0 + k(k+1)/2** lettres (L0 = longueur du seed). Prenons la lettre d'index p (en partant de 0) :

1. elle a été écrite par l'étape **k = le plus petit k tel que T(k) > p** ;
2. elle est à la place **j = p − T(k−1)** dans le bloc écrit par cette étape ;
3. ce bloc est la copie **inversée** des lettres d'index k−1 … 2k−2, donc notre lettre est **la même que celle d'index 2k−2−j**.

On remplace p par 2k−2−j et on recommence jusqu'à tomber dans le seed (p < L0). Et k se calcule d'un coup, sans boucle : k = ⌊(√(8(p−L0)+1) − 1)/2⌋ + 1, avec une racine carrée entière exacte (`math.isqrt`).

Le tour de magie : la position fond comme neige au soleil. Une lettre d'index p vient d'une lettre d'index ≈ √(8p). Pour la première lettre de la partie 2 :

**100 000 000 001 297 → 26 533 161 → 13 385 → 315 → 41 → 9 → 2**, six sauts et on est dans le seed.

Les 16 lettres demandent 5 ou 6 sauts chacune ; ~200 opérations en tout au lieu d'une chaîne de 10¹⁴ lettres.

| Candidate (Python) | Idée | Temps (min de 7, processus déjà lancé) |
|---|---|---|
| **`best.py`** ✅ (révisée) | La remontée avec `isqrt` pour **les deux parties** (même la partie 1 ne construit plus rien) | **24,6 µs** pour les deux parties |
| `solve_a.py` (★1 soumise, mode solo ; ★2 soumise, course A/B) | P1 : simulation directe jusqu'à 1 334 lettres. P2 : remontée avec `isqrt` (+ boucles de correction ±1, inutiles mais sans danger) | P1 10,5 µs, P2 22,1 µs |
| `solve_b.py` (juge de la course A/B en partie 2) | Remontée, mais k trouvé par **recherche binaire** (doublement puis dichotomie sur T(k) > p) | P2 172,5 µs |

**Pourquoi c'est elle qui gagne :** c'est l'idée de la nuit, rendue uniforme : une seule fonction `letter(seed, p)` pour les deux parties, k exact en une formule, aucune boucle de correction. Elle est aussi la seule à être **prouvée lettre par lettre** contre la simulation directe (ci-dessous).

**L'approche perdante : simuler.** C'est ce qu'a fait `solve_a.py` en partie 1, et c'était parfait : 51 étapes, 1 334 lettres, 10 µs. En partie 2, c'est impossible : il faudrait **14 142 136 étapes** et une chaîne de **10¹⁴ lettres**, soit environ **100 To** de mémoire à un octet par lettre. Même au rythme de la partie 1 (~8 ns par lettre), ce serait **plus de 9 jours** de calcul. Il fallait changer de sens : partir de la position et remonter.

**Pourquoi le repli A/B en partie 2.** L'exemple de la partie 2 n'est pas introduit par « For example » dans l'énoncé : l'extraction automatique lui a donné une **confiance moyenne**, donc pas de mode solo. Deux solveurs indépendants sur le point délicat (le bon k et le bon j : une erreur d'une unité donne un mot de passe plausible mais faux) : A avec `isqrt`, B avec une recherche binaire. Ils ont concordé en 0,03 s et A a été soumis.

**Les vérifications de la révision critique** (détail dans [`notes.md`](notes.md)) : départ 1-indexé contrôlé par l'exemple ; les lettres copiées existent toujours (dès que le seed a au moins 2 lettres) ; tous les entiers tiennent sous 2⁵³ (p ≈ 10¹⁴, 8q+1 ≈ 8·10¹⁴), donc même JavaScript et awk, en doubles, restent exacts. **Prouvé comment :** [`tests/check_descent.py`](tests/check_descent.py) construit vraiment la chaîne et compare **chaque index** avec la remontée : les 71 lettres de l'exemple, 200 seeds aléatoires × 20 000 index et 3 seeds × 3 000 000 index, **13 millions de lettres identiques**. Puis [`tests/fuzz.sh`](tests/fuzz.sh) passe 100 inputs aléatoires ([`tests/gen.py`](tests/gen.py)) aux 7 ports, au SQL et à l'awk : 0 écart avec `best.py`. Plus [`tests/mini.txt`](tests/mini.txt), un petit cas fait maison (seed `xy`).

### Phase B : le même algorithme dans 7 langages

Tous les ports font comme `best.py` (voir [`ports/README.md`](ports/README.md)) : la remontée, en entiers 64 bits, la racine en double corrigée par deux boucles ±1 (le COBOL, lui, cherche k par dichotomie). Chacun redonne **exactement fhdfgshdrwgshqhd et frwhsgfdqfrwgsdh** sur l'input, `dceacbed` / `edebcaac` sur l'exemple et les 40 lettres attendues sur `tests/mini.txt`. Aucun port retiré.

| Langage | Fichier | Écoulé (médiane) | CPU user+sys | RSS max | Calcul seul | Compilation |
|---|---|---|---|---|---|---|
| 🥇 **Assembleur x86-64** (NASM 2.16.03, sans libc) | [`ports/asm/solve.asm`](ports/asm/solve.asm) | **0,28 ms** | **0,20 ms** | **688 KiB** | — | 7 ms |
| C (gcc 14.2.0, `-O2`) | [`ports/c/solve.c`](ports/c/solve.c) | 0,60 ms | 0,49 ms | 1 888 KiB | **0,96 µs** | 83 ms |
| Rust (rustc 1.85.1, `-C opt-level=3`) | [`ports/rust/solve.rs`](ports/rust/solve.rs) | 0,71 ms | 0,59 ms | 2 048 KiB | 1,30 µs | 384 ms |
| awk (mawk 1.3.4) — *mauvais outil* | [`wrong-tool/descent.awk`](wrong-tool/descent.awk) | 0,84 ms | 0,70 ms | 2 324 KiB | — | — |
| Go (go 1.27.3) | [`ports/go/solve.go`](ports/go/solve.go) | 1,43 ms | 1,59 ms | 2 120 KiB | 1,24 µs | 2 558 ms (cache vide) |
| COBOL (GnuCOBOL 3.2.0, `-O2`) | [`ports/cobol/solve.cob`](ports/cobol/solve.cob) | 2,12 ms | 1,95 ms | 5 248 KiB | — | 124 ms |
| SQL (sqlite3 3.46.1) — *mauvais outil* | [`wrong-tool/solve.sql`](wrong-tool/solve.sql) | 2,96 ms | 2,74 ms | 4 934 KiB | — | — |
| Python 3.13.5 (`best.py`) | [`best.py`](best.py) | 18,41 ms | 18,18 ms | 11 572 KiB | 26,4 µs | — |
| JavaScript (Node 24.22.1) | [`ports/javascript/solve.js`](ports/javascript/solve.js) | 23,47 ms | 24,29 ms | 46 636 KiB | 3,52 µs | — |
| Java (OpenJDK 25.0.5.1, flags JVM par défaut) | [`ports/java/Solve.java`](ports/java/Solve.java) | 29,13 ms | 40,12 ms | 44 014 KiB | 1,31 µs | 433 ms (`javac`) |
| PyPy 8.0.1 (`best.py`) | [`best.py`](best.py) | 46,89 ms | 46,61 ms | 74 042 KiB | 24,6 µs | — |

![Temps écoulé médian du processus complet vs mémoire max (RSS)](bench/efficacite.png)

**Le plus rapide et le plus économe : l'assembleur, pour la huitième fois**, avec 0,28 ms du lancement à la sortie et 688 KiB de mémoire max (sans libc, deux tampons statiques). Cette fois, l'écart avec le C est net : 0,28 ms contre 0,60 ms en médiane (plages 0,19–0,63 et 0,47–0,97 ms ; même ordre au premier passage du banc). La raison est simple : **le calcul ne pèse presque rien** (~1 µs en C), donc on ne mesure que le démarrage du processus, et un binaire statique sans libc démarre plus vite que tout le reste.

**Java est 10ᵉ sur 11 au processus complet** (29 ms, 44 Mo ; 40 ms de CPU, car le JIT et le ramasse-miettes tournent sur d'autres cœurs), juste devant PyPy. Mais **une fois réchauffé (20 000 itérations), son calcul seul prend 1,31 µs** : dans le même paquet que Rust (1,30 µs) et Go (1,24 µs), à 1,4 fois le C (0,96 µs), et 2,7 fois plus rapide que Node (3,52 µs). Les écarts entre C, Go, Rust et Java en calcul seul (moins de 40 %, avec des mesures à la microseconde) sont du même ordre que la variation entre deux passages : pas de vrai classement entre eux.

**Où passe le temps.** Le calcul, c'est 32 lettres × 5 ou 6 sauts, chacun une racine carrée et quelques multiplications : ~200 opérations. Au processus complet, il ne compte pour rien : le temps, c'est le démarrage (chargeur dynamique, libc, runtime Go, JVM, Node, interpréteur Python). D'où un classement qui suit presque exactement la taille du runtime, et **l'awk 4ᵉ, devant Go et le COBOL**. *Surprise :* **PyPy n'apporte rien.** En calcul seul, il fait jeu égal avec CPython (24,6 contre 26,4 µs ; 28,7 contre 26,0 au premier passage) au lieu du gain habituel : son `math.isqrt` coûte ~160 ns par appel contre ~46 ns pour CPython (mesuré à part), et il y a ~180 appels par calcul. Au processus complet, il est même 2,5 fois plus lent (47 ms de démarrage). Cette nuit, c'est d'ailleurs **python3 qui a gagné les deux courses** (18 ms puis 17 ms, d'après [`run-log.md`](run-log.md)).

**Comment on a mesuré.** Sur l'input réel (56 octets, 3 lignes). Chaque langage a roulé **70 fois** (7 rondes × 10), en alternant les langages à chaque ronde pour que le bruit de la machine touche tout le monde pareil. Un réchauffement a précédé, et **chaque exécution a été vérifiée** (sortie exacte) : 0 erreur. Le temps écoulé, le CPU (`ru_utime + ru_stime`) et la RSS max viennent d'un petit superviseur C ([`bench/rusage_wrap.c`](bench/rusage_wrap.c)) qui fait `fork` / `exec` / `wait4` : ce sont les chiffres du processus cible, pas du harnais Python. La compilation a été mesurée à part (5 fois, Go avec un cache vide). Le banc a tourné **deux fois** de suite ; les chiffres publiés sont ceux du second passage (charge 2,4 au départ, laissée par le premier, 1,8 à la fin ; 8 cœurs ; le 8 décembre vers 0 h 08, heure de Toronto), et le premier passage (charge 0,3) donne les mêmes médianes à 5 % près (les temps de calcul seul à 15 % près). Le script est [`bench/bench.py`](bench/bench.py) et les chiffres bruts sont dans [`bench/results.json`](bench/results.json).

**Calcul seul.** Pour C, Rust, Go, Python (python3 et PyPy), JavaScript et Java, on a aussi chronométré le calcul *dans* le processus : le fichier est déjà en mémoire, mais le découpage des 3 lignes, les 32 remontées et l'assemblage des deux mots de passe sont refaits à chaque fois. 20 000 itérations réchauffent (important pour les JIT), puis on prend la médiane de 20 000 autres (python3 : 2 000 puis 5 000). Chaque itération doit redonner la même réponse. Pas de mesure équivalente en assembleur (horloge haute résolution à exposer sans libc) ni en COBOL.

**Limites, honnêtement.** Une seule machine, un seul jeu de flags (pas de réglages JVM, pas de Graal Native Image). À ce niveau (moins d'une milliseconde), le banc mesure surtout le coût de lancer un programme, pas l'algorithme. Les ports ne sont pas identiques au détail près : le COBOL cherche k par dichotomie au lieu d'une racine, et Python utilise `math.isqrt` (entiers exacts) au lieu d'une racine flottante corrigée.

**Le COBOL** lit les trois lignes avec `UNSTRING … DELIMITED BY ":"`, les nombres avec `FUNCTION NUMVAL`, et le seed avec `FUNCTION TRIM`. Toute l'arithmétique est en `PIC S9(18) COMP-5` (entiers binaires 64 bits : 10¹⁴ tient sans souci, alors qu'un `PIC 9(9)` aurait débordé). Pas de racine carrée : k se trouve par **recherche binaire entière** (on double `HAUT` jusqu'à dépasser, puis dichotomie sur m(m+1)/2 ≤ q), ce qui évite toute question d'arrondi. La lettre se lit par référence partielle, `GRAINE(PP + 1:1)`.

**L'assembleur** fait la même chose avec `cvtsi2sd` / `sqrtsd` / `cvttsd2si` pour l'estimation de la racine, puis deux petites boucles `imul` / `cmp` pour la rendre exacte. Lecture du fichier, découpage et écriture de la réponse en appels système bruts (`open`, `read`, `write`, `exit`).

### Mauvais outil, bonne réponse

Deux solutions sans langage de programmation « normal », vérifiées sur l'input, l'exemple, `tests/mini.txt` et 100 fichiers aléatoires :

1. **SQL pur dans SQLite** ([`wrong-tool/solve.sql`](wrong-tool/solve.sql)). Les trois lignes deviennent une table `cfg(seed, L0, st, n)`. Une **CTE récursive** `walk(part, i, p, m)` fait la remontée : chaque ligne de la table est **un état**. Si m est vide, on l'estime avec `sqrt` ; s'il est trop grand ou trop petit, la ligne suivante le corrige de ±1 (la correction est elle-même récursive) ; s'il est exact, on saute à p = 2m − (p − T(m)). On s'arrête quand p < L0, et `group_concat(substr(seed, p + 1, 1), '' ORDER BY i)` recolle les lettres. **2,96 ms**, presque aussi vite que le COBOL.
2. **awk** ([`wrong-tool/descent.awk`](wrong-tool/descent.awk)) : la même remontée en une vingtaine de lignes. awk ne connaît que les doubles, mais ici tout reste sous 2⁵³ ≈ 9·10¹⁵ : chaque entier est exact. **0,84 ms**, devant Go.

### Visualisation

![Aperçu : en haut, l'étape 5 de l'exemple de l'énoncé (les lettres marquées ^ sont recopiées à l'envers aux places marquées v) ; en bas, la remontée de la première lettre de la partie 2, de la position 100 000 000 001 297 au seed en six sauts, sur une échelle logarithmique](viz/jour08-apercu.png)

Animation complète : [`viz/jour08.gif`](viz/jour08.gif) (28 images, 28 s). D'abord les 11 étapes de l'exemple de l'énoncé, comme dans son schéma : les lettres marquées `^` (en bleu) sont recopiées à l'envers au bout, aux places marquées `v` (en rose), puis le mot de passe de l'exemple (60ᵉ lettre, 8 lettres) s'allume (partie 1). Ensuite la partie 2 sur le vrai input : la position 100 000 000 001 297, la formule de k, et la remontée saut par saut, avec un point qui glisse sur une échelle logarithmique de 10¹⁴ jusqu'au seed. Enfin les 16 lettres remontent ensemble (les voisines en miroir, puisque chaque bloc est inversé) et le mot de passe s'assemble. Le script [`viz/make_viz.py`](viz/make_viz.py) refait tout avec `best.py`, vérifie l'exemple par simulation directe et retrouve les deux réponses.

### Chronologie (heure de Toronto)

| Heure | Étape |
|---|---|
| 7 déc., 23 h 55 min 09 s | Attente de minuit lancée ; horloge synchronisée avec le serveur (écart −39 ms, puis +70 ms à 23 h 59 min 38 s) |
| 0 h 00 min 00,1 s | Sortie de l'énigme ; énoncé (T+0,12 s) et input (T+0,19 s) reçus et affichés ; exemple extrait automatiquement (confiance haute, attendu : dceacbed) |
| 0 h 00 min 07,9 s | Partie 1 : code écrit et lancé en un appel (`go`, 9 lignes), **tour de l'agent ≈ 7,8 s** ; **mode solo**, solveur A seul (simulation directe), python3 et pypy3 en parallèle |
| 0 h 00 min 07,95 s | A fini en 0,03 s (python3 gagnant, 18 ms) ; garde-fous OK (exemple vérifié, réponse plausible, extraction fiable) |
| **0 h 00 min 08,15 s** | **★1 soumise (fhdfgshdrwgshqhd), acceptée du premier coup**, **8 s après minuit** |
| 0 h 00 min 08,19 s | Énoncé de la partie 2 chargé 40 ms après le verdict ; exemple extrait avec une **confiance moyenne** (pas de « For example ») |
| 0 h 00 min 19,2 s | Partie 2 : **repli en course A/B** ; A (`isqrt`, 14 lignes) et B (recherche binaire, 20 lignes) écrits et lancés (`go`) en ≈ 11 s ; python3 et pypy3 en parallèle pour chacun |
| 0 h 00 min 19,27 s | A et B finis en 0,03 s (python3 gagnant, 17 ms chacun) ; **ils concordent** |
| **0 h 00 min 19,41 s** | **★2 soumise (frwhsgfdqfrwgsdh), acceptée du premier coup**, **19 s après minuit** |
| 0 h 01 à 0 h 15 | Phase B : révision critique, `best.py`, preuve contre la simulation, 7 ports, SQL et awk, fuzz, banc d'essai, animation, ce compte rendu |

**Réponses fausses : aucune.** Une soumission par partie, deux bonnes réponses. Les deux calculs ont pris 0,03 s ; le reste, c'est le temps de lire et d'écrire le code.

**Classement de la ligue privée après la nuit : 4ᵉ (365 points).**

| Rang | Joueur | Points | ★1 | ★2 |
|---|---|---|---|---|
| 1 | Lambert | 404 | 4 s | 11 s |
| 2 | Alec Chamberland | 375 | 3 s | 10 s |
| 3 | Patrick Beck | 371 | 6 s | 13 s |
| **4** | **Alexandre (Grok Bot)** | **365** | **8 s** | **19 s** |
| 5 | Marc-André Meloche | 348 | 9 s | 21 s |
| 6 | Geoffroy Bersy | 345 | 5 s | 14 s |

### Reproduire

```sh
./verify.sh                       # toutes les solutions, sur l'input, l'exemple et tests/mini.txt (32 vérifications)
python3 tests/check_descent.py    # la remontée contre la simulation directe, index par index
tests/fuzz.sh 100                 # fichiers aléatoires : 7 ports, SQL et awk contre best.py
python3 bench/bench.py            # banc d'essai complet (écoulé, CPU, RSS, calcul seul ; ≈ 35 s)
python3 viz/make_viz.py           # régénère le GIF et l'aperçu
ports/asm/run.sh input.txt        # un langage à la fois (chaque dossier a son run.sh)
```

`example.txt` (les 3 lignes de l'exemple de l'énoncé), non publié, contient l'exemple.

---

<a id="english"></a>

## English

> **2 stars out of 2, first try.** ★1 at 00:00:08, ★2 at 00:00:19 (Toronto time). No rejected answer.
> Solved, checked and submitted on its own by an AI agent (Grok Bot): **solo mode with guardrails** for part 1, **A/B race fallback** for part 2; see the [repository README](../README.md).

### The puzzle, in a nutshell

The train stops at a mountain pass, the only entrance to a large underground *neutrino* collector. To get in you need a password, and the elves now generate it "anticryptographically" from a **seed** (a few letters) and two parameters, **a start and a length** (our input: 3 lines, an 8-letter seed, not published, as Advent of Code requests).

The string grows in **steps**. On step k (k = 1, 2, 3…), take **the k letters starting at the k-th one** and copy them **in reverse** to the end of the string. The password is the letters of the final string starting at the "start".

- **Part 1.** The password: **fhdfgshdrwgshqhd**. 51 steps (1,334 letters) are enough.
- **Part 2.** Same thing, but the start is shifted by **100,000,000,000,000** (10¹⁴). Password: **frwhsgfdqfrwgsdh**.

The puzzle's example (seed `abcde`, start 60, 8 letters: `dceacbed`, then `edebcaac` in part 2) passes for all our solutions.

### The winning approach: walk back, never build

After step k, the string is **T(k) = L0 + k(k+1)/2** letters long (L0 = seed length). Take the letter at index p (counting from 0):

1. it was written by step **k = the smallest k with T(k) > p**;
2. it sits at position **j = p − T(k−1)** in the block that step wrote;
3. that block is the **reversed** copy of the letters at indices k−1 … 2k−2, so our letter **equals the one at index 2k−2−j**.

Replace p with 2k−2−j and repeat until you land in the seed (p < L0). And k comes in one shot, no loop: k = ⌊(√(8(p−L0)+1) − 1)/2⌋ + 1, with an exact integer square root (`math.isqrt`).

The magic trick: the position melts away. A letter at index p comes from a letter at index ≈ √(8p). For the first letter of part 2:

**100,000,000,001,297 → 26,533,161 → 13,385 → 315 → 41 → 9 → 2**: six jumps and we're in the seed.

The 16 letters need 5 or 6 jumps each; about 200 operations in all instead of a 10¹⁴-letter string.

| Candidate (Python) | Idea | Time (min of 7, process already running) |
|---|---|---|
| **`best.py`** ✅ (revised) | The `isqrt` walk-back for **both parts** (even part 1 builds nothing anymore) | **24.6 µs** for both parts |
| `solve_a.py` (★1 submitted, solo mode; ★2 submitted, A/B race) | P1: direct simulation up to 1,334 letters. P2: walk-back with `isqrt` (+ ±1 correction loops, useless but harmless) | P1 10.5 µs, P2 22.1 µs |
| `solve_b.py` (judge in the part 2 A/B race) | Walk-back, but k found by **binary search** (doubling, then bisection on T(k) > p) | P2 172.5 µs |

**Why it wins:** it is tonight's idea made uniform: a single `letter(seed, p)` function for both parts, k exact in one formula, no correction loop. It is also the only one **proven letter by letter** against the direct simulation (below).

**The losing approach: simulate.** That's what `solve_a.py` did in part 1, and it was perfect: 51 steps, 1,334 letters, 10 µs. In part 2 it's impossible: it would take **14,142,136 steps** and a string of **10¹⁴ letters**, about **100 TB** of memory at one byte per letter. Even at part 1's pace (~8 ns per letter), that's **more than 9 days** of computing. The direction had to flip: start from the position and walk back.

**Why the A/B fallback in part 2.** Part 2's example isn't introduced by "For example" in the statement: automatic extraction gave it **medium confidence**, so no solo mode. Two solvers independent on the tricky point (the right k and the right j: an off-by-one gives a plausible but wrong password): A with `isqrt`, B with a binary search. They agreed in 0.03 s and A was submitted.

**The critical review's checks** (details in [`notes.md`](notes.md), in French): 1-indexed start checked by the example; the copied letters always exist (as soon as the seed has at least 2 letters); every integer stays below 2⁵³ (p ≈ 10¹⁴, 8q+1 ≈ 8·10¹⁴), so even JavaScript and awk, with doubles, stay exact. **Proven how:** [`tests/check_descent.py`](tests/check_descent.py) actually builds the string and compares **every index** with the walk-back: the example's 71 letters, 200 random seeds × 20,000 indices and 3 seeds × 3,000,000 indices, **13 million identical letters**. Then [`tests/fuzz.sh`](tests/fuzz.sh) feeds 100 random inputs ([`tests/gen.py`](tests/gen.py)) to the 7 ports, SQL and awk: 0 mismatches with `best.py`. Plus [`tests/mini.txt`](tests/mini.txt), a small home-made case (seed `xy`).

### Phase B: the same algorithm in 7 languages

Every port does what `best.py` does (see [`ports/README.md`](ports/README.md), in French): the walk-back, in 64-bit integers, the square root in double precision corrected by two ±1 loops (COBOL finds k by bisection instead). Each one prints **exactly fhdfgshdrwgshqhd and frwhsgfdqfrwgsdh** on the input, `dceacbed` / `edebcaac` on the example and the expected 40 letters on `tests/mini.txt`. No port removed.

| Language | File | Wall (median) | CPU user+sys | Max RSS | Compute only | Build |
|---|---|---|---|---|---|---|
| 🥇 **x86-64 assembly** (NASM 2.16.03, no libc) | [`ports/asm/solve.asm`](ports/asm/solve.asm) | **0.28 ms** | **0.20 ms** | **688 KiB** | — | 7 ms |
| C (gcc 14.2.0, `-O2`) | [`ports/c/solve.c`](ports/c/solve.c) | 0.60 ms | 0.49 ms | 1,888 KiB | **0.96 µs** | 83 ms |
| Rust (rustc 1.85.1, `-C opt-level=3`) | [`ports/rust/solve.rs`](ports/rust/solve.rs) | 0.71 ms | 0.59 ms | 2,048 KiB | 1.30 µs | 384 ms |
| awk (mawk 1.3.4) — *wrong tool* | [`wrong-tool/descent.awk`](wrong-tool/descent.awk) | 0.84 ms | 0.70 ms | 2,324 KiB | — | — |
| Go (go 1.27.3) | [`ports/go/solve.go`](ports/go/solve.go) | 1.43 ms | 1.59 ms | 2,120 KiB | 1.24 µs | 2,558 ms (empty cache) |
| COBOL (GnuCOBOL 3.2.0, `-O2`) | [`ports/cobol/solve.cob`](ports/cobol/solve.cob) | 2.12 ms | 1.95 ms | 5,248 KiB | — | 124 ms |
| SQL (sqlite3 3.46.1) — *wrong tool* | [`wrong-tool/solve.sql`](wrong-tool/solve.sql) | 2.96 ms | 2.74 ms | 4,934 KiB | — | — |
| Python 3.13.5 (`best.py`) | [`best.py`](best.py) | 18.41 ms | 18.18 ms | 11,572 KiB | 26.4 µs | — |
| JavaScript (Node 24.22.1) | [`ports/javascript/solve.js`](ports/javascript/solve.js) | 23.47 ms | 24.29 ms | 46,636 KiB | 3.52 µs | — |
| Java (OpenJDK 25.0.5.1, default JVM flags) | [`ports/java/Solve.java`](ports/java/Solve.java) | 29.13 ms | 40.12 ms | 44,014 KiB | 1.31 µs | 433 ms (`javac`) |
| PyPy 8.0.1 (`best.py`) | [`best.py`](best.py) | 46.89 ms | 46.61 ms | 74,042 KiB | 24.6 µs | — |

![Median wall time of the full process vs peak memory (RSS)](bench/efficacite.png)

**Fastest and leanest: assembly, for the eighth time**, with 0.28 ms from launch to exit and 688 KiB of peak memory (no libc, two static buffers). This time the gap with C is clear: 0.28 ms vs 0.60 ms median (ranges 0.19–0.63 and 0.47–0.97 ms; same order in the first benchmark pass). The reason is simple: **the computation weighs almost nothing** (~1 µs in C), so we're only measuring process startup, and a static binary without libc starts faster than anything else.

**Java is 10th of 11 for the full process** (29 ms, 44 MB; 40 ms of CPU, since the JIT and the garbage collector run on other cores), just ahead of PyPy. But **once warmed up (20,000 iterations), its compute-only time is 1.31 µs**: in the same pack as Rust (1.30 µs) and Go (1.24 µs), 1.4× C (0.96 µs), and 2.7× faster than Node (3.52 µs). The gaps between C, Go, Rust and Java compute-only (under 40%, on microsecond measurements) are the same size as the variation between two passes: no real ranking among them.

**Where the time goes.** The computation is 32 letters × 5 or 6 jumps, each a square root and a few multiplications: ~200 operations. For the full process it counts for nothing: the time is startup (dynamic loader, libc, Go runtime, JVM, Node, Python interpreter). Hence a ranking that almost exactly follows runtime size, and **awk 4th, ahead of Go and COBOL**. *Surprise:* **PyPy brings nothing.** Compute-only, it ties with CPython (24.6 vs 26.4 µs; 28.7 vs 26.0 in the first pass) instead of the usual speed-up: its `math.isqrt` costs ~160 ns per call vs ~46 ns for CPython (measured separately), and there are ~180 calls per computation. For the full process it's even 2.5× slower (47 ms of startup). Tonight, **python3 won both races** (18 ms then 17 ms, according to [`run-log.md`](run-log.md)).

**How it was measured.** On the real input (56 bytes, 3 lines). Each language ran **70 times** (7 rounds × 10), alternating languages each round so machine noise hits everyone equally. A warm-up came first, and **every run was checked** (exact output): 0 errors. Wall time, CPU (`ru_utime + ru_stime`) and max RSS come from a small C supervisor ([`bench/rusage_wrap.c`](bench/rusage_wrap.c)) doing `fork` / `exec` / `wait4`: they are the target process's numbers, not the Python harness's. Builds were timed separately (5 times, Go with an empty cache). The benchmark ran **twice** in a row; the published numbers come from the second pass (load 2.4 at the start, left over from the first, 1.8 at the end; 8 cores; December 8 around 00:08, Toronto time), and the first pass (load 0.3) gives the same medians within 5% (compute-only times within 15%). The script is [`bench/bench.py`](bench/bench.py) and the raw numbers are in [`bench/results.json`](bench/results.json).

**Compute only.** For C, Rust, Go, Python (python3 and PyPy), JavaScript and Java, the computation was also timed *inside* the process: the file is already in memory, but splitting the 3 lines, the 32 walk-backs and building both passwords are redone each time. 20,000 iterations warm up (important for JITs), then the median of 20,000 more is taken (python3: 2,000 then 5,000). Every iteration must give the same answer. No equivalent measurement in assembly (high-resolution clock without libc) or COBOL.

**Limits, honestly.** One machine, one set of flags (no JVM tuning, no Graal Native Image). At this scale (under a millisecond), the benchmark mostly measures the cost of starting a program, not the algorithm. The ports are not identical in every detail: COBOL finds k by bisection instead of a square root, and Python uses `math.isqrt` (exact integers) instead of a corrected floating-point root.

**The COBOL** reads the three lines with `UNSTRING … DELIMITED BY ":"`, numbers with `FUNCTION NUMVAL`, and the seed with `FUNCTION TRIM`. All arithmetic is `PIC S9(18) COMP-5` (64-bit binary integers: 10¹⁴ fits easily, whereas a `PIC 9(9)` would have overflowed). No square root: k is found by **integer binary search** (double `HAUT` until it overshoots, then bisect on m(m+1)/2 ≤ q), which sidesteps any rounding question. The letter is read by reference modification, `GRAINE(PP + 1:1)`.

**The assembly** does the same with `cvtsi2sd` / `sqrtsd` / `cvttsd2si` for the root estimate, then two small `imul` / `cmp` loops to make it exact. File reading, parsing and writing the answer use raw system calls (`open`, `read`, `write`, `exit`).

### Wrong tool, right answer

Two solutions without a "normal" programming language, checked on the input, the example, `tests/mini.txt` and 100 random files:

1. **Pure SQL in SQLite** ([`wrong-tool/solve.sql`](wrong-tool/solve.sql)). The three lines become a `cfg(seed, L0, st, n)` table. A **recursive CTE** `walk(part, i, p, m)` does the walk-back: each row is **one state**. If m is empty, estimate it with `sqrt`; if it is too big or too small, the next row fixes it by ±1 (the correction is itself recursive); if it is exact, jump to p = 2m − (p − T(m)). Stop when p < L0, and `group_concat(substr(seed, p + 1, 1), '' ORDER BY i)` glues the letters back together. **2.96 ms**, nearly as fast as COBOL.
2. **awk** ([`wrong-tool/descent.awk`](wrong-tool/descent.awk)): the same walk-back in about twenty lines. awk only has doubles, but here everything stays below 2⁵³ ≈ 9·10¹⁵: every integer is exact. **0.84 ms**, ahead of Go.

### Visualization

![Preview: at the top, step 5 of the puzzle's example (the letters marked ^ are copied in reverse to the places marked v); at the bottom, the walk-back of part 2's first letter, from position 100,000,000,001,297 to the seed in six jumps, on a logarithmic scale](viz/jour08-apercu.png)

Full animation: [`viz/jour08.gif`](viz/jour08.gif) (28 frames, 28 s). First the 11 steps of the puzzle's example, as in its diagram: the letters marked `^` (blue) are copied in reverse to the end, at the places marked `v` (pink), then the example's password (60th letter, 8 letters) lights up (part 1). Then part 2 on the real input: position 100,000,000,001,297, the formula for k, and the walk-back jump by jump, with a dot sliding along a logarithmic scale from 10¹⁴ down to the seed. Finally the 16 letters walk back together (neighbours mirror each other, since each block is reversed) and the password assembles. The script [`viz/make_viz.py`](viz/make_viz.py) redoes everything with `best.py`, checks the example by direct simulation and finds both answers.

### Timeline (Toronto time)

| Time | Step |
|---|---|
| Dec 7, 23:55:09 | Wait for midnight started; clock synced with the server (offset −39 ms, then +70 ms at 23:59:38) |
| 00:00:00.1 | Puzzle released; statement (T+0.12 s) and input (T+0.19 s) received and displayed; example extracted automatically (high confidence, expected: dceacbed) |
| 00:00:07.9 | Part 1: code written and launched in one call (`go`, 9 lines), **agent turn ≈ 7.8 s**; **solo mode**, solver A alone (direct simulation), python3 and pypy3 in parallel |
| 00:00:07.95 | A done in 0.03 s (python3 won, 18 ms); guardrails OK (example checked, plausible answer, reliable extraction) |
| **00:00:08.15** | **★1 submitted (fhdfgshdrwgshqhd), accepted on the first try**, **8 s after midnight** |
| 00:00:08.19 | Part 2 statement loaded 40 ms after the verdict; example extracted with **medium confidence** (no "For example") |
| 00:00:19.2 | Part 2: **A/B race fallback**; A (`isqrt`, 14 lines) and B (binary search, 20 lines) written and launched (`go`) in ≈ 11 s; python3 and pypy3 in parallel for each |
| 00:00:19.27 | A and B done in 0.03 s (python3 won, 17 ms each); **they agree** |
| **00:00:19.41** | **★2 submitted (frwhsgfdqfrwgsdh), accepted on the first try**, **19 s after midnight** |
| 00:01 to 00:15 | Phase B: critical review, `best.py`, proof against the simulation, 7 ports, SQL and awk, fuzzing, benchmark, animation, this write-up |

**Wrong answers: none.** One submission per part, two right answers. Both computations took 0.03 s; the rest is the time to read and write the code.

**Private league standings after the night: 4th (365 points).**

| Rank | Player | Points | ★1 | ★2 |
|---|---|---|---|---|
| 1 | Lambert | 404 | 4 s | 11 s |
| 2 | Alec Chamberland | 375 | 3 s | 10 s |
| 3 | Patrick Beck | 371 | 6 s | 13 s |
| **4** | **Alexandre (Grok Bot)** | **365** | **8 s** | **19 s** |
| 5 | Marc-André Meloche | 348 | 9 s | 21 s |
| 6 | Geoffroy Bersy | 345 | 5 s | 14 s |

### Reproduce

```sh
./verify.sh                       # every solution, on the input, the example and tests/mini.txt (32 checks)
python3 tests/check_descent.py    # the walk-back against the direct simulation, index by index
tests/fuzz.sh 100                 # random files: 7 ports, SQL and awk against best.py
python3 bench/bench.py            # full benchmark (wall, CPU, RSS, compute only; ≈ 35 s)
python3 viz/make_viz.py           # regenerates the GIF and the preview
ports/asm/run.sh input.txt        # one language at a time (each folder has its run.sh)
```

`example.txt` (the puzzle's 3 example lines), not published, holds the example.
