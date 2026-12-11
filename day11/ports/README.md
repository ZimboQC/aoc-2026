# Jour 11 — ports

Tous les ports font comme [`best.py`](../best.py) :

```
analyse : "acc = acc + X" ou "acc = X - acc", suivi éventuellement de "if acc < Y" ou "if acc > Y"
P1      : acc = 2026 ; chaque instruction est appliquée si sa condition est vraie ; réponse = acc final
P2      : S = {2026} ; pour chaque instruction, de la dernière à la première :
            préimage : + X  -> décalage de -X ;  X - acc -> réflexion v -> X - v
            sans condition : S = préimage
            avec condition : S = (préimage ∩ domaine où la condition est vraie)
                                 ∪ (S ∩ domaine où la condition est fausse)
            tri par borne basse, fusion des intervalles qui se touchent ou se chevauchent
          réponse = somme des longueurs des intervalles finaux
```

Chacun lit le fichier donné et imprime exactement `20000939` puis `181611556387898` sur l'input, et `3545` puis `40` sur
l'exemple de l'énoncé. Aucun port retiré. [`../verify.sh`](../verify.sh) les compare à `best.py` sur 60 programmes aléatoires
(`tests/gen.py`) : 0 écart.

**Entiers.** Valeurs intermédiaires entre −1,5 × 10¹⁴ et 6 × 10¹³, réponse ~1,8 × 10¹⁴ : 64 bits partout (`PIC S9(18) COMP-5`
en COBOL, `i64` / `long` / `int64` / `dq`). JavaScript reste exact sans BigInt (valeurs sous 2⁵³).
Les bornes infinies sont représentées par ±10¹⁸ (ou ±2⁶⁰), jamais atteintes par l'ensemble final.

**Tris.** C : `qsort` ; Rust : `sort_unstable` ; Go : `sort.Slice` ; Java : tri d'indices (`Integer[]`) ; JavaScript : `sort` ;
COBOL : tri rapide maison ; assembleur : tri par tas (le tri rapide maison donnait une faute de segmentation sur l'input, remplacé en phase B).

| Langage | Outil | Commande de compilation |
|---|---|---|
| asm | NASM 2.16 + ld | `nasm -f elf64 solve.asm && ld -o solve solve.o` (aucun libc ; tableaux obtenus par mmap) |
| c | gcc 14 | `gcc -O2 -o solve solve.c` |
| rust | rustc 1.85 | `rustc -C opt-level=3 -o solve solve.rs` |
| go | Go 1.27 | `go build -o solve solve.go` |
| cobol | GnuCOBOL 3.2 | `cobc -x -O2 -free -o solve solve.cob` (tables `OCCURS`) |
| javascript | Node 24 | aucune : `node solve.js input.txt` |
| java | OpenJDK 21 (javac + java) | `javac -d /tmp/aoc11_java Solve.java` puis `java -cp /tmp/aoc11_java Solve input.txt` |

Avec `AOC_BENCH="réchauffement,n"`, les ports C, Rust, Go, JavaScript et Java (et `best.py`) chronomètrent le calcul seul
(analyse comprise, les deux parties) : réchauffement puis médiane de N itérations.

Le binaire COBOL peut écrire un avertissement de libxml sur stderr : c'est la bibliothèque de la machine, sans effet sur la sortie.
