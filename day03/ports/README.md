# Ports du jour 3

Chaque dossier contient `solve.*` et un `run.sh` qui compile dans `/tmp` (jetable) puis exécute :

```sh
ports/<langage>/run.sh chemin/vers/input.txt   # imprime partie 1, puis partie 2
```

Même algorithme partout : on lit la carte (grille de booléens + liste des arbres en ordre de lecture),
puis, pour chaque paire d'arbres (p, q) avec q plus bas et pas plus à gauche, v = q − p = (a, b)
(a > 0, b ≥ 0) est le vecteur d'arête « canonique » d'au plus un carré. On teste les deux autres
coins q + (−b, a) et p + (−b, a). Chaque carré est vu une seule fois ; ceux avec b = 0 sont les
carrés alignés (partie 1). O(n²) paires pour n arbres (1 235 ici, soit 762 000 paires).

`best.py` (Python) fait la même énumération, mais par vecteur d'arête avec un bitset ; voir le
README du jour.

| Langage | Outil | Commande de compilation |
|---|---|---|
| asm | NASM 2.16 + ld | `nasm -f elf64 solve.asm && ld -o solve solve.o` (aucun libc ; grille fixe, carte ≤ 512 × 512) |
| c | gcc 14 | `gcc -O2 -o solve solve.c` |
| rust | rustc 1.85 | `rustc -C opt-level=3 -o solve solve.rs` |
| go | Go 1.27 | `go build -o solve solve.go` |
| cobol | GnuCOBOL 3.2 | `cobc -x -O2 -free -o solve solve.cob` (carte ≤ 512 × 512, ≤ 100 000 arbres) |
| javascript | Node 24 | aucune : `node solve.js input.txt` |
| java | OpenJDK 25 (javac + java) | `javac -d /tmp/aoc03_java Solve.java` puis `java -cp /tmp/aoc03_java Solve input.txt` (flags JVM par défaut) |

Avec `AOC_BENCH=1`, les ports C, Rust, Go, JavaScript et Java (et `best.py`) chronomètrent le
calcul seul (analyse de la carte comprise) : réchauffement puis médiane de N itérations
(`AOC_BENCH_WARMUP`, `AOC_BENCH_N`).

Le binaire COBOL écrit un avertissement de libxml sur stderr (« compiled against libxml 212 using
older 209 ») : c'est la bibliothèque de la machine, sans effet sur la sortie.
