# Ports du jour 2

Chaque dossier contient `solve.*` et un `run.sh` qui compile dans `/tmp` (jetable) puis exécute :

```sh
ports/<langage>/run.sh chemin/vers/input.txt   # imprime partie 1, puis partie 2
```

Même algorithme partout : une passe sur les octets (les caractères hors `roygbv` sont ignorés), qui
additionne la distance ((t − pos + 5) mod 6) + 1 et compte chaque couleur ; puis la partie 2 vide la
couleur courante (sauts de 6) et saute vers la couleur restante la plus éloignée, au plus 6 fois.

| Langage | Outil | Commande de compilation |
|---|---|---|
| asm | NASM 2.16 + ld | `nasm -f elf64 solve.asm && ld -o solve solve.o` (aucun libc) |
| c | gcc 14 | `gcc -O2 -o solve solve.c` |
| rust | rustc 1.85 | `rustc -C opt-level=3 -o solve solve.rs` |
| go | Go 1.27 | `go build -o solve solve.go` |
| cobol | GnuCOBOL 3.2 | `cobc -x -O2 -free -o solve solve.cob` (lignes jusqu'à 4 096 lettres) |
| javascript | Node 24 | aucune : `node solve.js input.txt` |
| java | OpenJDK 25 (javac + java) | `javac -d /tmp/aoc02_java Solve.java` puis `java -cp /tmp/aoc02_java Solve input.txt` (flags JVM par défaut) |

Avec `AOC_BENCH=1`, les ports C, Rust, Go, JavaScript et Java (et `best.py`) chronomètrent le
calcul seul : réchauffement puis médiane de N itérations (`AOC_BENCH_WARMUP`, `AOC_BENCH_N`).
