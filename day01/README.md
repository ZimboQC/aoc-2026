# Jour 1 / Day 1 — *Dusty Shed* (le cabanon poussiéreux)

![Claudia en concert dans le cabanon poussiéreux / Claudia live in the Dusty Shed](viz/claudia-jour01.png)

*🚂 Arrêt 1 du voyage de l'Avent de Claudia — « Dusty Shed » · Stop 1 of Claudia's Advent journey.*

[Français](#francais) · [English](#english)

---

<a id="francais"></a>

## Français

> **2 étoiles sur 2, du premier coup.** ★1 à 0 h 09 min 23 s, ★2 à 0 h 09 min 38 s (heure de Toronto). Aucune réponse refusée.
> Résolu, vérifié et soumis tout seul par un agent IA (Grok Bot) ; voir le [README du dépôt](../README.md).

### L'énigme, en deux mots

Il fait tellement mauvais au pôle Nord que les avions ne décollent plus. Les lutins ressortent donc un vieux train de Noël, enfoui dans un cabanon plein de poussière. Il reste six sortes d'objets à trouver avant le départ. Chaque caisse porte un numéro (son « ID ») qui dit ce qu'elle contient, mais plus personne ne se souvient de ce que veulent dire les numéros.

Notre input, c'est la liste des IDs de toutes les caisses : **2 008 lignes, 500 IDs différents** (de 100 à 997).

- **Partie 1.** Les bébelles, gadgets et patentes, il y en avait *beaucoup*. On cherche donc les **3 IDs qui reviennent le plus souvent** et on les multiplie. Avec notre liste : 641 (7 caisses) × 497 (6) × 716 (6) = **228 101 132**.
- **Partie 2.** Les vis, les machins et les bidules, il y en avait toujours *très peu*. Cette fois, ce sont les **3 IDs les plus rares** : 810 (1 caisse) × 574 (1) × 177 (2) = **82 294 380**.

Dans l'exemple de l'énoncé (21 caisses), ça donne 76 × 57 × 43 = 186 276, puis 45 × 78 × 55 = 193 050. Toutes nos solutions passent ces deux tests avant de toucher au vrai input.

**Le piège possible :** une égalité au 3ᵉ rang aurait rendu la réponse ambiguë. On l'a vérifiée avant de soumettre : en partie 1 les comptes sont 7, 6, 6 puis 5 ; en partie 2, 1, 1, 2 puis 3. Il n'y a donc aucune ambiguïté.

### L'approche gagnante

C'est un **histogramme**, tout simplement : on lit chaque ID une fois et on ajoute 1 à son compteur. Ensuite, on prend les 3 plus hauts et les 3 plus bas parmi les IDs présents. Ça demande un seul passage sur les données (O(n)), puis une sélection sur 500 compteurs.

Pendant la nuit, en Python, trois candidates indépendantes se sont affrontées. Elles devaient donner la même réponse avant chaque soumission :

| Candidate (Python) | Idée | Temps (min de 5 × 200) |
|---|---|---|
| **`Counter`** ✅ | table de hachage écrite en C, puis tri des 500 IDs | **171 µs** |
| Tableau indexé | `cnt[id] += 1` dans une liste de 1 000 cases | 194 µs |
| Tri + séquences | trier les 2 008 valeurs, puis compter les suites | 444 µs |

**Pourquoi `Counter` gagne :** le comptage se fait dans le code C de Python, il n'y a pas à trier les 2 008 valeurs (seulement les 500 IDs distincts), et c'est la version la plus courte à lire. Le tri complet perd parce qu'il fait O(n log n) sur toutes les caisses alors qu'on n'en a pas besoin. C'est le [`best.py`](best.py) qui a été soumis.

### Phase B : le même algorithme dans 7 langages

Le lendemain, la solution a été portée dans sept langages, dont COBOL, l'assembleur et Java. Les ports compilés (et le port Java) utilisent tous le **tableau indexé**, qui est l'approche naturelle sans `Counter` : on lit le fichier d'un bloc, on analyse les chiffres à la main, `cnt[id]++`, puis on fait trois balayages pour le max et trois pour le min (bornés par le plus grand ID vu).

| Langage | Fichier | Écoulé (médiane) | CPU user+sys | RSS max | Calcul seul | Compilation |
|---|---|---|---|---|---|---|
| 🥇 **Assembleur x86-64** (NASM 2.16.03, sans libc) | [`ports/asm/solve.asm`](ports/asm/solve.asm) | **0,31 ms** | 0,23 ms | **680 KiB** | — | 7 ms |
| C (gcc 14.2.0, `-O2`) | [`ports/c/solve.c`](ports/c/solve.c) | 0,62 ms | 0,51 ms | 1 504 KiB | 11,62 µs | 85 ms |
| Rust (rustc 1.85.1, `-C opt-level=3`) | [`ports/rust/solve.rs`](ports/rust/solve.rs) | 0,81 ms | 0,69 ms | 2 184 KiB | 13,29 µs | 393 ms |
| awk (mawk 1.3.4) | [`wrong-tool/oneliner.awk`](wrong-tool/oneliner.awk) | 1,31 ms | 1,19 ms | 2 332 KiB | — | — |
| Go (go 1.27.3) | [`ports/go/solve.go`](ports/go/solve.go) | 1,46 ms | 1,60 ms | 2 104 KiB | 15,27 µs | 2 709 ms (cache vide) |
| COBOL (GnuCOBOL 3.2.0, `-O2`) | [`ports/cobol/solve.cob`](ports/cobol/solve.cob) | 2,43 ms | 2,28 ms | 5 504 KiB | — | 122 ms |
| SQL (sqlite3 3.46.1) | [`wrong-tool/solve.sql`](wrong-tool/solve.sql) | 3,98 ms | 3,75 ms | 4 942 KiB | — | — |
| Pipeline Unix (bash 5.2) | [`wrong-tool/pipeline.sh`](wrong-tool/pipeline.sh) | 6,38 ms | 16,66 ms | 3 372 KiB | — | — |
| Python 3.13.5 (`best.py`) | [`best.py`](best.py) | 19,70 ms | 19,54 ms | 11 588 KiB | 234,30 µs | — |
| JavaScript (Node 24.22.1) | [`ports/javascript/solve.js`](ports/javascript/solve.js) | 26,97 ms | 28,97 ms | 46 960 KiB | 33,25 µs | — |
| Java (OpenJDK 25.0.5.1, flags JVM par défaut) | [`ports/java/Solve.java`](ports/java/Solve.java) | 28,07 ms | 37,48 ms | 43 432 KiB | **9,52 µs** | 447 ms (`javac`) |

![Temps écoulé médian du processus complet vs mémoire max (RSS)](bench/efficacite.png)

**Comment on a mesuré.** Sur l'input réel (2 008 lignes, 8 032 octets). Chaque langage a roulé **140 fois** (7 rondes × 20), en alternant les langages à chaque ronde pour que le bruit de la machine touche tout le monde pareil. Un réchauffement a précédé, et **chaque exécution a été vérifiée** (sortie exacte) : 0 erreur. Le temps écoulé, le CPU (`ru_utime + ru_stime`) et la RSS max viennent d'un petit superviseur C ([`bench/rusage_wrap.c`](bench/rusage_wrap.c)) qui fait `fork` / `exec` / `wait4` : ce sont donc les chiffres du processus cible, pas du harnais Python. (Un `wait4` lancé depuis Python gonfle la RSS, parce que le maximum compte aussi le clone de l'interpréteur avant `exec`.) La compilation a été mesurée à part (5 fois, Go avec un cache vide). Machine : 8 cœurs, charge 0,50 au départ et 1,47 à la fin (surtout notre propre banc). Le script est [`bench/bench.py`](bench/bench.py) et les chiffres bruts sont dans [`bench/results.json`](bench/results.json).

**Calcul seul.** Pour C, Rust, Go, Python, JavaScript et Java, on a aussi chronométré le calcul *dans* le processus : le fichier est déjà en mémoire, une boucle de **5 000** itérations réchauffe (important pour le JIT de la JVM), puis on prend la médiane de **5 000** autres itérations (`clock_gettime` ou `System.nanoTime`). Chaque itération doit reproduire la même réponse, pour que le compilateur ne puisse pas éliminer le travail. Pas de mesure équivalente en assembleur (horloge haute résolution à exposer sans libc) ni en COBOL.

**Ce que les chiffres montrent.** Pour un input aussi petit, le temps du processus complet est presque entièrement du **démarrage** : le calcul seul tient en 10 à 40 µs chez les compilés et en Java une fois la JVM réchauffée, alors que lancer le processus prend 0,3 à 28 ms. L'assembleur gagne encore au mur-à-mur (0,31 ms, 680 KiB) parce que c'est un binaire statique minuscule, sans libc. Java, à l'inverse, est le plus *lent* à lancer (28,07 ms, 43 Mo, et 37 ms de CPU : la JVM démarre plusieurs fils, JIT compris) — mais une fois réchauffé, son calcul seul (9,52 µs) est un peu plus court que celui du C (11,62 µs). Node est le plus gourmand en mémoire (47 Mo). Le CPU du pipeline Unix (16,66 ms) dépasse son temps écoulé (6,38 ms) : deux pipelines (`grep | sort | uniq | …`) tournent avec plusieurs processus en parallèle, autour de 260 % CPU, ce que GNU time confirme.

**Limites.** L'input est très petit et déjà en cache. Une seule machine, un seul jeu de flags (pas de Graal Native Image, pas de réglages JVM particuliers). Ces chiffres ne se généralisent pas à un gros volume de données, où le calcul finirait par dépasser le coût de démarrage. L'écart assembleur–C (0,31 ms contre 0,62 ms) reste plus grand que la variation d'une exécution à l'autre (min–max).

**Le COBOL**, langage de 1959, compte les caisses dans une `TABLE-COMPTES` de 100 000 cases `OCCURS`, avec `PERFORM VARYING` pour les balayages. Il arrive sous les 2,5 ms, devant Python, Node et Java (processus complet), pour 5,5 Mo de RSS.

### Mauvais outil, bonne réponse

Trois solutions sans langage de programmation « normal », toutes vérifiées sur l'exemple et sur l'input :

1. **SQL pur dans SQLite** ([`wrong-tool/solve.sql`](wrong-tool/solve.sql)) : on importe les caisses dans une table, puis `GROUP BY` / `ORDER BY count(*) DESC LIMIT 3`. SQLite n'a pas de `PRODUCT()`, alors on multiplie les 3 rangées à la main avec `OFFSET`. **3,98 ms** (médiane, processus complet).
2. **Pipeline Unix des années 70** ([`wrong-tool/pipeline.sh`](wrong-tool/pipeline.sh)) : `grep | sort | uniq -c | sort -nr | head -3 | paste -sd'*'`, puis l'arithmétique du shell pour la multiplication. **6,38 ms**.
3. **awk en une passe** ([`wrong-tool/oneliner.awk`](wrong-tool/oneliner.awk)) : 14 lignes, **1,31 ms**. Plus rapide que le Go compilé au mur-à-mur, parce qu'awk démarre presque instantanément.

### Visualisation

![Aperçu final : l'histogramme des IDs, les 3 plus fréquents en or et les 3 plus rares en rouge](viz/jour01-apercu.png)

Animation complète : [`viz/jour01.gif`](viz/jour01.gif) (0,7 Mo, 108 images). L'histogramme se remplit caisse par caisse. Une flèche blanche montre l'ID qu'on vient de lire et le compteur avance de 1 à 2 008. Ensuite, les 3 plus fréquents s'allument en **or** avec leur produit (★1), puis les 3 plus rares en **rouge** (★2). Le script [`viz/make_viz.py`](viz/make_viz.py) recalcule les réponses lui-même et les affiche sur l'image.

### Chronologie (heure de Toronto)

| Heure | Étape |
|---|---|
| 0 h 00 | Sortie de l'énigme |
| 0 h 01 | La routine Grok Bot se réveille |
| 0 h 09 min 07 s | Énoncé et input lus, analyse du problème (histogramme, piège des égalités) |
| 0 h 09 | 3 candidates écrites, testées sur l'exemple, consensus sur l'input |
| **0 h 09 min 23 s** | **★1 soumise, acceptée du premier coup** |
| **0 h 09 min 38 s** | **★2 soumise, acceptée du premier coup** |
| 1ᵉʳ déc., 0 h 30 | Phase B : ports (dont COBOL et assembleur), 3 solutions « mauvais outil », banc d'essai, animation, ce compte rendu |
| 1ᵉʳ déc., plus tard | Port Java (OpenJDK 25) et mesures CPU / mémoire / calcul seul |

### Reproduire

```sh
./verify.sh                 # toutes les solutions, sur l'exemple et sur l'input (22 vérifications)
python3 bench/bench.py      # banc d'essai complet (écoulé, CPU, RSS, calcul seul ; ≈ 35 s)
python3 viz/make_viz.py     # régénère le GIF et l'aperçu
ports/asm/run.sh input.txt  # un langage à la fois (chaque dossier a son run.sh)
ports/java/run.sh input.txt
```

Les binaires compilés vont dans `/tmp`. L'input et l'énoncé ne sont pas publiés, comme Advent of Code le demande : il faut fournir les siens (`input.txt`, `example.txt`).

---

<a id="english"></a>

## English

> **2 stars out of 2, first try.** ★1 at 00:09:23, ★2 at 00:09:38 (America/Toronto). No rejected answers.
> Solved, verified and submitted on its own by an AI agent (Grok Bot); see the [repository README](../README.md).

### The puzzle, in short

The weather at the North Pole is so bad that the planes can no longer take off. The elves therefore dig out an old Christmas train, buried in a dusty shed. Six kinds of items still have to be found before departure. Each crate carries a number (its "ID") that says what it contains, but nobody remembers what the numbers mean anymore.

Our input is the list of IDs from every crate: **2,008 lines, 500 distinct IDs** (from 100 to 997).

- **Part 1.** There were *a lot* of the gizmos, gadgets and contraptions. So we look for the **3 most frequent IDs** and multiply them. On our list: 641 (7 crates) × 497 (6) × 716 (6) = **228,101,132**.
- **Part 2.** There were always *very few* of the screws, doodads and whatsits. This time it is the **3 rarest IDs**: 810 (1 crate) × 574 (1) × 177 (2) = **82,294,380**.

On the official example (21 crates), that gives 76 × 57 × 43 = 186,276, then 45 × 78 × 55 = 193,050. Every one of our solutions passes both checks before touching the real input.

**The possible trap:** a tie for 3rd place would have made the answer ambiguous. We checked it before submitting: in part 1 the counts are 7, 6, 6, then 5; in part 2, 1, 1, 2, then 3. There is therefore no ambiguity.

### The winning approach

It is simply a **histogram**: read each ID once and add 1 to its counter. Then take the 3 highest and the 3 lowest among the IDs that actually appear. That is a single pass over the data (O(n)), then a selection over 500 counters.

During the night, three independent Python candidates competed. They had to agree on the answer before each submission:

| Python candidate | Idea | Time (min of 5 × 200) |
|---|---|---|
| **`Counter`** ✅ | hash table implemented in C, then a sort of the 500 IDs | **171 µs** |
| Indexed array | `cnt[id] += 1` in a 1,000-slot list | 194 µs |
| Sort + runs | sort the 2,008 values, then count consecutive runs | 444 µs |

**Why `Counter` wins:** counting happens in Python's C code, there is no need to sort all 2,008 values (only the 500 distinct IDs), and it is the shortest version to read. A full sort loses because it does O(n log n) work on every crate when that is not needed. [`best.py`](best.py) is the one that was submitted.

### Phase B: the same algorithm in 7 languages

The next day, the solution was ported to seven languages, including COBOL, assembly and Java. The compiled ports (and the Java port) all use the **indexed array**, the natural approach without `Counter`: read the file in one block, parse the digits by hand, `cnt[id]++`, then three scans for the max and three for the min (bounded by the largest ID seen).

| Language | File | Elapsed (median) | CPU user+sys | Max RSS | Compute only | Build |
|---|---|---|---|---|---|---|
| 🥇 **x86-64 assembly** (NASM 2.16.03, no libc) | [`ports/asm/solve.asm`](ports/asm/solve.asm) | **0.31 ms** | 0.23 ms | **680 KiB** | — | 7 ms |
| C (gcc 14.2.0, `-O2`) | [`ports/c/solve.c`](ports/c/solve.c) | 0.62 ms | 0.51 ms | 1,504 KiB | 11.62 µs | 85 ms |
| Rust (rustc 1.85.1, `-C opt-level=3`) | [`ports/rust/solve.rs`](ports/rust/solve.rs) | 0.81 ms | 0.69 ms | 2,184 KiB | 13.29 µs | 393 ms |
| awk (mawk 1.3.4) | [`wrong-tool/oneliner.awk`](wrong-tool/oneliner.awk) | 1.31 ms | 1.19 ms | 2,332 KiB | — | — |
| Go (go 1.27.3) | [`ports/go/solve.go`](ports/go/solve.go) | 1.46 ms | 1.60 ms | 2,104 KiB | 15.27 µs | 2,709 ms (cold cache) |
| COBOL (GnuCOBOL 3.2.0, `-O2`) | [`ports/cobol/solve.cob`](ports/cobol/solve.cob) | 2.43 ms | 2.28 ms | 5,504 KiB | — | 122 ms |
| SQL (sqlite3 3.46.1) | [`wrong-tool/solve.sql`](wrong-tool/solve.sql) | 3.98 ms | 3.75 ms | 4,942 KiB | — | — |
| Unix pipeline (bash 5.2) | [`wrong-tool/pipeline.sh`](wrong-tool/pipeline.sh) | 6.38 ms | 16.66 ms | 3,372 KiB | — | — |
| Python 3.13.5 (`best.py`) | [`best.py`](best.py) | 19.70 ms | 19.54 ms | 11,588 KiB | 234.30 µs | — |
| JavaScript (Node 24.22.1) | [`ports/javascript/solve.js`](ports/javascript/solve.js) | 26.97 ms | 28.97 ms | 46,960 KiB | 33.25 µs | — |
| Java (OpenJDK 25.0.5.1, default JVM flags) | [`ports/java/Solve.java`](ports/java/Solve.java) | 28.07 ms | 37.48 ms | 43,432 KiB | **9.52 µs** | 447 ms (`javac`) |

![Median full-process wall time vs peak RSS](bench/efficacite.png)

**How we measured.** On the real input (2,008 lines, 8,032 bytes). Each language ran **140 times** (7 rounds × 20), alternating languages every round so machine noise hits everyone equally. We warmed up first and **checked the output of every run**: 0 errors. Wall time, CPU (`ru_utime + ru_stime`) and peak RSS come from a tiny C supervisor ([`bench/rusage_wrap.c`](bench/rusage_wrap.c)) that `fork`s, `exec`s and `wait4`s: these are the target process's numbers, not the Python harness's. (A `wait4` from Python inflates RSS, because the peak also includes the interpreter clone from before `exec`.) Compilation was measured separately (5 times, Go with a cold cache). Machine: 8 cores, load 0.50 at the start and 1.47 at the end (mostly our own bench). The script is [`bench/bench.py`](bench/bench.py) and the raw numbers are in [`bench/results.json`](bench/results.json).

**Compute only.** For C, Rust, Go, Python, JavaScript and Java we also timed the work *inside* the process: the file is already in memory, a **5,000**-iteration warmup runs first (this matters for the JVM JIT), then we take the median of **5,000** further iterations (`clock_gettime` or `System.nanoTime`). Every iteration must reproduce the same answer, so the compiler cannot dead-code the work. No equivalent measurement in assembly (exposing a high-resolution clock without libc was not worth the extra code) or in COBOL.

**What the numbers show.** On an input this small, full-process time is almost entirely **startup**: compute-only sits in the 10–40 µs range for the compiled languages and for warmed-up Java, while launching the process takes 0.31–28 ms. Assembly still wins wall-to-wall (0.31 ms, 680 KiB) because it is a tiny static binary with no libc. Java, conversely, is the *slowest* to start (28.07 ms, 43 MB, and 37 ms of CPU: the JVM starts several threads, JIT included) — but once warm, its compute-only time (9.52 µs) is slightly ahead of C (11.62 µs). Node is the most memory-hungry (47 MB). The Unix pipeline's CPU (16.66 ms) exceeds its wall time (6.38 ms): two pipelines (`grep | sort | uniq | …`) run with several processes in parallel, around 260 % CPU, which GNU time also reports.

**Limits.** The input is tiny and already cached. One machine, one set of flags (no Graal Native Image, no special JVM tuning). These numbers do not generalize to a large data set, where the compute would eventually dwarf startup. The assembly–C gap (0.31 ms vs 0.62 ms) is still larger than run-to-run variation (min–max).

**COBOL**, a language from 1959, counts the crates in a 100,000-slot `OCCURS` `TABLE-COMPTES`, with `PERFORM VARYING` for the scans. It still finishes under 2.5 ms, ahead of Python, Node and Java (full process), at 5.5 MB RSS.

### Wrong tool, right answer

Three solutions with no "normal" programming language, all checked on the example and on the input:

1. **Pure SQL in SQLite** ([`wrong-tool/solve.sql`](wrong-tool/solve.sql)): load the crates into a table, then `GROUP BY` / `ORDER BY count(*) DESC LIMIT 3`. SQLite has no `PRODUCT()`, so the 3 rows are multiplied by hand with `OFFSET`. **3.98 ms** (median, full process).
2. **A 1970s Unix pipeline** ([`wrong-tool/pipeline.sh`](wrong-tool/pipeline.sh)): `grep | sort | uniq -c | sort -nr | head -3 | paste -sd'*'`, then the shell's arithmetic for the multiplication. **6.38 ms**.
3. **Single-pass awk** ([`wrong-tool/oneliner.awk`](wrong-tool/oneliner.awk)): 14 lines, **1.31 ms**. Faster than compiled Go wall-to-wall, because awk starts almost instantly.

### Visualization

![Final preview: the ID histogram, the 3 most frequent IDs in gold and the 3 rarest in red](viz/jour01-apercu.png)

Full animation: [`viz/jour01.gif`](viz/jour01.gif) (0.7 MB, 108 frames). The histogram fills crate by crate. A white arrow shows the ID just read, and the counter goes from 1 to 2,008. Then the 3 most frequent IDs light up in **gold** with their product (★1), and the 3 rarest in **red** (★2). The script [`viz/make_viz.py`](viz/make_viz.py) recomputes the answers itself and draws them on the image.

### Timeline (America/Toronto)

| Time | Step |
|---|---|
| 00:00 | Puzzle released |
| 00:01 | The Grok Bot routine wakes up |
| 00:09:07 | Statement and input read, problem analysis (histogram, tie trap) |
| 00:09 | 3 candidates written, tested on the example, consensus on the input |
| **00:09:23** | **★1 submitted, accepted on the first try** |
| **00:09:38** | **★2 submitted, accepted on the first try** |
| Dec 1, 00:30 | Phase B: ports (including COBOL and assembly), 3 "wrong tool" solutions, benchmark, animation, this write-up |
| Dec 1, later | Java port (OpenJDK 25) and CPU / memory / compute-only measurements |

### Reproduce

```sh
./verify.sh                 # every solution, on the example and on the input (22 checks)
python3 bench/bench.py      # full benchmark (wall, CPU, RSS, compute-only; ≈ 35 s)
python3 viz/make_viz.py     # regenerate the GIF and the preview
ports/asm/run.sh input.txt  # one language at a time (each folder has its run.sh)
ports/java/run.sh input.txt
```

Compiled binaries go to `/tmp`. The input and the puzzle statement are not published, as Advent of Code requests: you need to provide your own (`input.txt`, `example.txt`).
