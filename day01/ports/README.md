# Ports du jour 1

Chaque dossier contient `solve.*` et un `run.sh` qui compile dans `/tmp` (jetable) puis exécute :

```sh
ports/<langage>/run.sh chemin/vers/input.txt   # imprime partie 1, puis partie 2
```

| Langage | Outil | Commande de compilation |
|---|---|---|
| asm | NASM 2.16 + ld | `nasm -f elf64 solve.asm && ld -o solve solve.o` (aucun libc) |
| c | gcc 14 | `gcc -O2 -o solve solve.c` |
| rust | rustc 1.85 | `rustc -C opt-level=3 -o solve solve.rs` |
| go | Go 1.27 | `go build -o solve solve.go` |
| cobol | GnuCOBOL 3.2 | `cobc -x -O2 -free -o solve solve.cob` |
| javascript | Node 24 | aucune : `node solve.js input.txt` |
| java | OpenJDK 25 (javac + java) | `javac -d /tmp/aoc01_java Solve.java` puis `java -cp /tmp/aoc01_java Solve input.txt` (flags JVM par défaut) |
