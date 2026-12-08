# Jour 8 — ports

Tous les ports font comme [`best.py`](../best.py) : la chaîne n'est jamais construite. Pour chaque
lettre demandée (16 en partie 1, 16 en partie 2), on remonte de la position p vers le seed :

```
tant que p ≥ L0 :
    q = p − L0
    k = ⌊(isqrt(8q + 1) − 1) / 2⌋ + 1        # l'étape qui a écrit la lettre p
    j = p − (L0 + (k − 1)·k / 2)              # sa place dans le bloc de cette étape
    p = 2k − 2 − j                            # le bloc est une copie inversée : on remonte
lettre = seed[p]
```

Chacun lit le fichier donné et imprime exactement `fhdfgshdrwgshqhd` puis `frwhsgfdqfrwgsdh` sur
l'input, `dceacbed` / `edebcaac` sur l'exemple, et les 40 lettres attendues sur `tests/mini.txt`.
Aucun port retiré. `tests/fuzz.sh` les compare à `best.py` sur 100 inputs aléatoires : 0 écart.

**Entiers 64 bits partout.** p ≈ 1,0e14, 8q+1 ≈ 8e14, k(k−1) ≈ 2e14 : bien sous 2⁶³, et même sous
2⁵³, donc JavaScript (doubles) reste exact sans BigInt. La racine se fait en double (`sqrt`) puis se
corrige par deux boucles entières ±1, au cas où l'arrondi tombe à côté d'un carré parfait.

| Langage | Outil | Commande de compilation |
|---|---|---|
| asm | NASM 2.16 + ld | `nasm -f elf64 solve.asm && ld -o solve solve.o` (aucun libc ; `sqrtsd` + correction ; fichier ≤ 64 Kio, mot de passe ≤ 255 lettres) |
| c | gcc 14 | `gcc -O2 -o solve solve.c -lm` (seed ≤ 255 lettres, mot de passe ≤ 63) |
| rust | rustc 1.85 | `rustc -C opt-level=3 -o solve solve.rs` |
| go | Go 1.27 | `go build -o solve solve.go` |
| cobol | GnuCOBOL 3.2 | `cobc -x -O2 -free -o solve solve.cob` (tout en `PIC S9(18) COMP-5` ; k par recherche binaire entière, pas de racine) |
| javascript | Node 24 | aucune : `node solve.js input.txt` |
| java | OpenJDK 25 (javac + java) | `javac -d /tmp/aoc08_java Solve.java` puis `java -cp /tmp/aoc08_java Solve input.txt` (flags JVM par défaut) |

Avec `AOC_BENCH=1`, les ports C, Rust, Go, JavaScript et Java (et `best.py`) chronomètrent le
calcul seul (découpage des 3 lignes compris) : réchauffement puis médiane de N itérations
(`AOC_BENCH_WARMUP`, `AOC_BENCH_N`).

Le binaire COBOL écrit un avertissement de libxml sur stderr (« compiled against libxml 212 using
older 209 ») : c'est la bibliothèque de la machine, sans effet sur la sortie.
