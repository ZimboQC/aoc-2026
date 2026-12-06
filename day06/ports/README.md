# Ports du jour 6

Chaque dossier contient `solve.*` et un `run.sh` qui compile dans `/tmp` (jetable) puis exécute :

```sh
ports/<langage>/run.sh chemin/vers/input.txt        # imprime partie 1, puis « x,y » (partie 2)
ports/<langage>/run.sh chemin/vers/example.txt ex   # 2e argument = paramètres de l'exemple
```

Même algorithme partout, le même que `best.py` :

1. lecture des lignes `id-v,v,…`, jusqu'à 4 voisins par lumière dans un tableau indexé par l'ID,
   une arête déjà vue est ignorée (l'input ne les écrit qu'une fois, mais rien ne l'oblige) ;
2. coin = le plus petit ID de degré 2 ; rangée 0 le long du bord (le voisin de degré < 4 qui
   n'est pas le précédent) ;
3. case (r, j) = l'unique voisin de (r−1, j) qui n'est ni (r−2, j) ni (r−1, j±1) ; chaque case
   est contrôlée (exactement un candidat, sinon erreur) ;
4. partie 1 : la case (k/2, k/2) ; partie 2 : x = colonne, y = rangée, les 8 matrices
   orthogonales entières, translation fixée par la lumière 1, contrôle par 2 et 3 ; deux
   orientations qui donneraient deux réponses différentes = erreur.

Le « mode exemple » (2e argument) remplace les cibles de notre énoncé (1→(47,30), 2→(29,59),
3→(56,35), lumière 2026) par celles de l'exemple (1→(11,20), 2→(10,22), 3→(12,20), lumière 7).

| Langage | Outil | Commande de compilation |
|---|---|---|
| asm | NASM 2.16 + ld | `nasm -f elf64 solve.asm && ld -o solve solve.o` (aucun libc ; fichier ≤ 1 Mio, ID < 65 536, k ≤ 256) |
| c | gcc 14 | `gcc -O2 -o solve solve.c` (fichier ≤ 4 Mio, ID < 65 536) |
| rust | rustc 1.85 | `rustc -C opt-level=3 -o solve solve.rs` |
| go | Go 1.27 | `go build -o solve solve.go` |
| cobol | GnuCOBOL 3.2 | `cobc -x -O2 -free -o solve solve.cob` (ligne ≤ 512 caractères, ID ≤ 8 191, k ≤ 100) |
| javascript | Node 24 | aucune : `node solve.js input.txt` |
| java | OpenJDK 25 (javac + java) | `javac -d /tmp/aoc06_java Solve.java` puis `java -cp /tmp/aoc06_java Solve input.txt` (flags JVM par défaut) |

Avec `AOC_BENCH=1`, les ports C, Rust, Go, JavaScript et Java (et `best.py`) chronomètrent le
calcul seul (lecture des lignes comprise) : réchauffement puis médiane de N itérations
(`AOC_BENCH_WARMUP`, `AOC_BENCH_N`).

Le binaire COBOL écrit un avertissement de libxml sur stderr (« compiled against libxml 212 using
older 209 ») : c'est la bibliothèque de la machine, sans effet sur la sortie.
