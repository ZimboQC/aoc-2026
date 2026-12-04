# Ports du jour 4

Chaque dossier contient `solve.*` et un `run.sh` qui compile dans `/tmp` (jetable) puis exécute :

```sh
ports/<langage>/run.sh chemin/vers/input.txt   # imprime partie 1, puis partie 2
```

Même algorithme partout, le même que `best.py` : la période minimale d'un code-barres avec des
« ? » est le plus petit p tel que chaque colonne r (caractères r, r + p, r + 2p, …) n'a qu'une
seule couleur connue. On teste p = 1, 2, … ; pour chaque colonne, on retient la première couleur
connue et on passe au p suivant dès qu'une autre couleur la contredit. p = n réussit toujours.
Partie 1 : somme sur les lignes. Partie 2 : les lignes recollées (on enlève les sauts de ligne),
20 000 caractères ici. Au pire O(n × réponse) ; ici, presque chaque mauvaise période tombe dès la
colonne 0.

| Langage | Outil | Commande de compilation |
|---|---|---|
| asm | NASM 2.16 + ld | `nasm -f elf64 solve.asm && ld -o solve solve.o` (aucun libc ; fichier ≤ 4 Mio) |
| c | gcc 14 | `gcc -O2 -o solve solve.c` (fichier ≤ 4 Mio) |
| rust | rustc 1.85 | `rustc -C opt-level=3 -o solve solve.rs` |
| go | Go 1.27 | `go build -o solve solve.go` |
| cobol | GnuCOBOL 3.2 | `cobc -x -O2 -free -o solve solve.cob` (lignes ≤ 512 caractères, ≤ 200 000 en tout) |
| javascript | Node 24 | aucune : `node solve.js input.txt` |
| java | OpenJDK 25 (javac + java) | `javac -d /tmp/aoc04_java Solve.java` puis `java -cp /tmp/aoc04_java Solve input.txt` (flags JVM par défaut) |

Avec `AOC_BENCH=1`, les ports C, Rust, Go, JavaScript et Java (et `best.py`) chronomètrent le
calcul seul (découpage des lignes compris) : réchauffement puis médiane de N itérations
(`AOC_BENCH_WARMUP`, `AOC_BENCH_N`).

En COBOL, `CH` et `OK` sont des mots réservés (la première compilation a échoué) : les variables
s'appellent `CAR` et `COHERENT`. Le binaire COBOL écrit un avertissement de libxml sur stderr
(« compiled against libxml 212 using older 209 ») : c'est la bibliothèque de la machine, sans effet
sur la sortie.
