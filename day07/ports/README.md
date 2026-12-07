# Ports du jour 7

Chaque dossier contient `solve.*` et un `run.sh` qui compile dans `/tmp` (jetable) puis exécute :

```sh
ports/<langage>/run.sh chemin/vers/input.txt   # imprime « x,y » de SHOVEL (partie 1), puis de X (partie 2)
```

Un lieu absent ou non déterminé par les instructions s'imprime `?` (c'est le cas de X dans l'exemple
de l'énoncé, qui n'en parle pas).

Même algorithme partout, le même que `best.py` :

1. chaque ligne est une équation, la même pour x et pour y : `N is at a,b` → N − O = (a,b)
   (O = origine), `N is dx,dy from S` → N − S = (dx,dy), `N is between A and B` → 2N − A − B = 0.
   Un nom défini plusieurs fois donne plusieurs équations ; aucune n'écrase l'autre ;
2. les équations à deux termes passent dans un **union-find pondéré** : chaque lieu = racine de sa
   classe + décalage entier ; l'origine reste toujours racine ; deux définitions incompatibles =
   erreur. 893 noms → 440 classes (origine comprise) ;
3. les 341 « between » réécrites sur les racines forment une matrice 341 × 439 (+ 2 seconds membres) ;
   **Gauss–Jordan modulo p = 999 999 937** (inverse par p − 2) ;
4. un lieu est déterminé si sa racine est l'origine, ou une colonne pivot dont la ligne réduite ne
   touche aucune autre colonne ; valeur = second membre ramené dans (−p/2, p/2) + décalage.

**Pourquoi modulo p plutôt que des fractions.** L'arithmétique dans Z/p est exacte : pas de flottant,
pas de dénominateurs qui grossissent, et tout tient dans 64 bits (produits < p² < 10¹⁸, ce qui
permet aussi au COBOL de rester en `PIC S9(18) COMP-5`). La valeur trouvée est la vraie valeur
rationnelle réduite modulo p ; comme `best.py` (en `Fraction`) montre que les réponses sont des
entiers et qu'elles sont bien plus petites que p/2, le résultat est identique. Un pivot multiple de p
changerait le rang : c'est improbable (p ≈ 10⁹, coefficients ±1, ±2) et c'est contrôlé par les
120 fichiers aléatoires de `tests/fuzz.sh` et par l'awk, qui travaille avec un autre nombre premier.

| Langage | Outil | Commande de compilation |
|---|---|---|
| asm | NASM 2.16 + ld | `nasm -f elf64 solve.asm && ld -o solve solve.o` (aucun libc ; fichier ≤ 1 Mio, 8 191 noms, 1 024 « between », 1 022 classes) |
| c | gcc 14 | `gcc -O2 -o solve solve.c` (8 191 noms) |
| rust | rustc 1.85 | `rustc -C opt-level=3 -o solve solve.rs` |
| go | Go 1.27 | `go build -o solve solve.go` |
| cobol | GnuCOBOL 3.2 | `cobc -x -O2 -free -o solve solve.cob` (ligne ≤ 256 caractères, 8 191 noms, 1 024 « between » et 1 024 classes) |
| javascript | Node 24 | aucune : `node solve.js input.txt` (`mul()` découpe les produits pour rester sous 2⁵³) |
| java | OpenJDK 25 (javac + java) | `javac -d /tmp/aoc07_java Solve.java` puis `java -cp /tmp/aoc07_java Solve input.txt` (flags JVM par défaut) |

Avec `AOC_BENCH=1`, les ports C, Rust, Go, JavaScript et Java (et `best.py`) chronomètrent le
calcul seul (découpage des lignes compris) : réchauffement puis médiane de N itérations
(`AOC_BENCH_WARMUP`, `AOC_BENCH_N`).

Le binaire COBOL écrit un avertissement de libxml sur stderr (« compiled against libxml 212 using
older 209 ») : c'est la bibliothèque de la machine, sans effet sur la sortie.
