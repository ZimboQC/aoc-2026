# Jour 10 — ports

Tous les ports font comme [`best.py`](../best.py), sans le dédoublonnage des robots identiques (aucun doublon sur l'input) :

```
régions : blocs séparés par une ligne vide ; un compartiment par robot @ (BFS), cases numérotées de 0 (le départ)
          T[d][i] = case atteinte depuis i dans la direction d (i si un # bloque)
P1      : BFS de chaque robot jusqu'aux abris, affectation robots → abris de coût minimal par masques ; produit des régions
P2      : état joint = entier en base mixte Σ pos_i × Π taille_j (j < i) ; A* avec
            h = max( distance de chaque robot à son abri le plus proche,
                     table exacte de chaque paire de robots si |Ca| × |Cb| ≤ 1000 (itération de valeur) )
          file par seaux de f (dernier entré, premier sorti), table de hachage « meilleur g connu » ; arrêt au 1er état de h = 0
          un état de f ≥ 16 384 (8 192 en COBOL) est une impasse (h = 2^29) : abandonné
```

Chacun lit le fichier donné et imprime exactement `57388498944` puis `1097652175` sur l'input, `48384` puis `11424` sur
l'exemple de l'énoncé et `70` puis `55` sur `tests/mini.txt`. Aucun port retiré. `tests/fuzz.sh` les compare à `best.py`
sur 100 entrées aléatoires : 0 écart.

**Entiers.** Les réponses (~5,7·10¹⁰) dépassent 32 bits : produits en 64 bits partout (`PIC S9(18) COMP-5` en COBOL,
`i64`/`long`/`int64`). Les états joints (≤ 17¹² ≈ 5,8·10¹⁴ ici) restent sous 2⁵³ : JavaScript reste exact sans BigInt.

| Langage | Outil | Commande de compilation |
|---|---|---|
| asm | NASM 2.16 + ld | `nasm -f elf64 solve.asm && ld -o solve solve.o` (aucun libc ; tableaux statiques en .bss) |
| c | gcc 14 | `gcc -O2 -o solve solve.c` |
| rust | rustc 1.85 | `rustc -C opt-level=3 -o solve solve.rs` |
| go | Go 1.27 | `go build -o solve solve.go` |
| cobol | GnuCOBOL 3.2 | `cobc -x -O2 -free -o solve solve.cob` (tables `OCCURS`, index 0 rangés à +1 ; pas de récursion) |
| javascript | Node 24 | aucune : `node solve.js input.txt` (tableaux typés, `Map` pour le meilleur g) |
| java | OpenJDK 21 (javac + java) | `javac -d /tmp/aoc10_java Solve.java` puis `java -cp /tmp/aoc10_java Solve input.txt` (flags JVM par défaut) |

Avec `AOC_BENCH=1`, les ports C, Rust, Go, JavaScript et Java (et `best.py`) chronomètrent le calcul seul (découpage des
régions compris, les deux parties) : réchauffement puis médiane de N itérations (`AOC_BENCH_WARMUP`, `AOC_BENCH_N`).

Le binaire COBOL peut écrire un avertissement de libxml sur stderr (« compiled against libxml 212 using older 209 ») :
c'est la bibliothèque de la machine, sans effet sur la sortie.
