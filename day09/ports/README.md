# Jour 9 — ports

Tous les ports font comme [`best.py`](../best.py), avec un retour arrière par journal au lieu de
copies (même ordre de recherche, donc la même boucle même sur un plan ambigu) :

```
arêtes : 2p = p–(p+1) (droite), 2p+1 = p–(p+C) (bas) ; st[e] = -1 inconnue, 0 coupée, 1 posée
init   : # et bords → 0 ; trace intacte → ses 4 arêtes ; file = arêtes fixées + passage sur chaque case
case p : posées = 2 → inconnues à 0 ; posées + inconnues = 2 → inconnues à 1 ; posées > 2 ou < 2 possibles → contradiction
P1     : propager la règle des cases jusqu'au point fixe ; somme sur les cases à 2 arêtes posées
P2     : idem + à chaque arête posée a–b : ea = fin[a], eb = fin[b] ;
           si ea = b : boucle fermée → permise seulement si nb_posées = nb_cases
           sinon fin[ea] = eb, fin[eb] = ea ; si ea et eb voisins (et pas la dernière arête) → arête ea–eb à 0
         s'il reste des inconnues : décision sur la première (1, puis 0), journal (tr, ftr) pour défaire
```

Chacun lit le fichier donné et imprime exactement `7976009703` puis `8752893467` sur l'input, les
réponses des trois exemples de l'énoncé et `222262` / `425395` sur `tests/mini.txt`. Aucun port
retiré. `tests/fuzz.sh` les compare à `best.py` sur 100 plans aléatoires, dont 33 ambigus (là, le
retour arrière travaille vraiment) : 0 écart. Sur l'input, la propagation suffit : 0 décision.

**Entiers.** Les réponses (~9e9) dépassent 32 bits : sommes en 64 bits partout (`PIC S9(18) COMP-5`
en COBOL, `i64`/`long`/`int64`), et sous 2⁵³, donc JavaScript reste exact sans BigInt.

| Langage | Outil | Commande de compilation |
|---|---|---|
| asm | NASM 2.16 + ld | `nasm -f elf64 solve.asm && ld -o solve solve.o` (aucun libc ; tableaux statiques en .bss : fichier ≤ 1 Mio, grille ≤ 65 536 cases ; pile de décisions explicite) |
| c | gcc 14 | `gcc -O2 -o solve solve.c` |
| rust | rustc 1.85 | `rustc -C opt-level=3 -o solve solve.rs` |
| go | Go 1.27 | `go build -o solve solve.go` |
| cobol | GnuCOBOL 3.2 | `cobc -x -O2 -free -o solve solve.cob` (tables `OCCURS` de 256 × 256 cases au plus, index 0 rangés à +1 ; pas de récursion : pile de décisions `DECISIONS`) |
| javascript | Node 24 | aucune : `node solve.js input.txt` (tableaux typés) |
| java | OpenJDK 25 (javac + java) | `javac -d /tmp/aoc09_java Solve.java` puis `java -cp /tmp/aoc09_java Solve input.txt` (flags JVM par défaut) |

Avec `AOC_BENCH=1`, les ports C, Rust, Go, JavaScript et Java (et `best.py`) chronomètrent le
calcul seul (découpage de la grille compris, les deux parties) : réchauffement puis médiane de N
itérations (`AOC_BENCH_WARMUP`, `AOC_BENCH_N`).

Le binaire COBOL peut écrire un avertissement de libxml sur stderr (« compiled against libxml 212
using older 209 ») : c'est la bibliothèque de la machine, sans effet sur la sortie.
