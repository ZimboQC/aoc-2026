# Ports du jour 5

Chaque dossier contient `solve.*` et un `run.sh` qui compile dans `/tmp` (jetable) puis exécute :

```sh
ports/<langage>/run.sh chemin/vers/input.txt   # imprime partie 1, puis partie 2
```

Même algorithme partout, le même que `best.py` : chaque bouton est une fonction valeur → valeur.
Les ports la calculent **en entier, chiffre par chiffre** : ajout `v·10^len(A) + A` (ou A si
l'écran montre 0), `[*A]`, `[/A]`, `[bksp]` = v / 10, `[oct]` = chiffres de v en base 8 relus en
base 10 (v mod 8, v / 8), `[A->B]` = chaque chiffre décimal égal à A devient B (v mod 10, v / 10).
Un zéro de tête disparaît tout seul, comme `int()` en Python.
Partie 1 : trois couches de BFS, dédoublonnage par recherche linéaire dans les valeurs vues
(84 ici), sans plafond, entiers de 64 bits. Partie 2 : BFS sur 0..9999, un octet « vu » par
valeur et une file de 10 000 entiers ; un bouton qui dépasserait 9999 ne fait rien.

Limite des ports : `[A->B]` à **un chiffre** de chaque côté (c'est le cas de l'énoncé et de
notre input) ; un autre remplacement est refusé (message ou code de sortie 1).
`best.py`, SQL, awk et jq, eux, font le remplacement en texte et acceptent plusieurs chiffres.

| Langage | Outil | Commande de compilation |
|---|---|---|
| asm | NASM 2.16 + ld | `nasm -f elf64 solve.asm && ld -o solve solve.o` (aucun libc ; fichier ≤ 64 Kio, ≤ 64 boutons) |
| c | gcc 14 | `gcc -O2 -o solve solve.c` (fichier ≤ 64 Kio, ≤ 64 boutons) |
| rust | rustc 1.85 | `rustc -C opt-level=3 -o solve solve.rs` |
| go | Go 1.27 | `go build -o solve solve.go` |
| cobol | GnuCOBOL 3.2 | `cobc -x -O2 -free -o solve solve.cob` (ligne ≤ 4 096 caractères, ≤ 64 boutons) |
| javascript | Node 24 | aucune : `node solve.js input.txt` |
| java | OpenJDK 25 (javac + java) | `javac -d /tmp/aoc05_java Solve.java` puis `java -cp /tmp/aoc05_java Solve input.txt` (flags JVM par défaut) |

Avec `AOC_BENCH=1`, les ports C, Rust, Go, JavaScript et Java (et `best.py`) chronomètrent le
calcul seul (lecture des boutons comprise) : réchauffement puis médiane de N itérations
(`AOC_BENCH_WARMUP`, `AOC_BENCH_N`).

Le binaire COBOL écrit un avertissement de libxml sur stderr (« compiled against libxml 212 using
older 209 ») : c'est la bibliothèque de la machine, sans effet sur la sortie.
