# Jour 1 — *Dusty Shed* (le cabanon poussiéreux)

> **2 étoiles sur 2, du premier coup.** ★1 à 0 h 09 min 23 s, ★2 à 0 h 09 min 38 s (heure de Toronto). Aucune réponse refusée.
> Résolu, vérifié et soumis tout seul par un agent IA (Grok Bot) qui suit la méthode pstack ; voir le [README](../README.md).

![Animation : l'histogramme se remplit caisse par caisse, puis les 3 IDs les plus fréquents s'allument en or et les 3 plus rares en rouge](viz/jour01.gif)

## L'énigme, en deux mots

Il fait tellement mauvais au pôle Nord que les avions ne décollent plus. Les lutins ressortent donc un vieux train de Noël, enfoui dans un cabanon plein de poussière. Il reste six sortes d'objets à trouver avant le départ. Chaque caisse porte un numéro (son « ID ») qui dit ce qu'elle contient, mais plus personne ne se souvient de ce que veulent dire les numéros.

Notre input, c'est la liste des IDs de toutes les caisses : **2 008 lignes, 500 IDs différents** (de 100 à 997).

- **Partie 1.** Les bébelles, gadgets et patentes, il y en avait *beaucoup*. On cherche donc les **3 IDs qui reviennent le plus souvent** et on les multiplie. Avec notre liste : 641 (7 caisses) × 497 (6) × 716 (6) = **228 101 132**.
- **Partie 2.** Les vis, les machins et les bidules, il y en avait toujours *très peu*. Cette fois, ce sont les **3 IDs les plus rares** : 810 (1 caisse) × 574 (1) × 177 (2) = **82 294 380**.

Dans l'exemple de l'énoncé (21 caisses), ça donne 76 × 57 × 43 = 186 276, puis 45 × 78 × 55 = 193 050. Toutes nos solutions passent ces deux tests avant de toucher au vrai input.

**Le piège possible :** une égalité au 3ᵉ rang aurait rendu la réponse ambiguë. On l'a vérifiée avant de soumettre : en partie 1 les comptes sont 7, 6, 6 puis 5 ; en partie 2, 1, 1, 2 puis 3. Il n'y a donc aucune ambiguïté.

## L'approche gagnante

C'est un **histogramme**, tout simplement : on lit chaque ID une fois et on ajoute 1 à son compteur. Ensuite, on prend les 3 plus hauts et les 3 plus bas parmi les IDs présents. Ça demande un seul passage sur les données (O(n)), puis une sélection sur 500 compteurs.

Pendant la nuit, en Python, trois candidates indépendantes se sont affrontées. Elles devaient donner la même réponse avant chaque soumission (le « consensus » de pstack) :

| Candidate (Python) | Idée | Temps (min de 5 × 200) |
|---|---|---|
| **`Counter`** ✅ | table de hachage écrite en C, puis tri des 500 IDs | **171 µs** |
| Tableau indexé | `cnt[id] += 1` dans une liste de 1 000 cases | 194 µs |
| Tri + séquences | trier les 2 008 valeurs, puis compter les suites | 444 µs |

**Pourquoi `Counter` gagne :** le comptage se fait dans le code C de Python, il n'y a pas à trier les 2 008 valeurs (seulement les 500 IDs distincts), et c'est la version la plus courte à lire. Le tri complet perd parce qu'il fait O(n log n) sur toutes les caisses alors qu'on n'en a pas besoin. C'est le [`best.py`](best.py) qui a été soumis.

## Phase B : le même algorithme dans 6 langages

Le lendemain, la solution a été portée dans six langages, dont deux pour le plaisir. Les ports compilés utilisent tous le **tableau indexé**, qui est l'approche naturelle sans `Counter` : on lit le fichier d'un bloc, on analyse les chiffres à la main, `cnt[id]++`, puis on fait trois balayages pour le max et trois pour le min (bornés par le plus grand ID vu).

| Langage | Fichier | Compilation (médiane) | Exécution (médiane) | Min | Appels système (strace -c) |
|---|---|---|---|---|---|
| 🥇 **Assembleur x86-64** (NASM, sans libc) | [`ports/asm/solve.asm`](ports/asm/solve.asm) | 7 ms | **0,14 ms** | 0,12 ms | 7 |
| C (gcc -O2) | [`ports/c/solve.c`](ports/c/solve.c) | 50 ms | 0,49 ms | 0,34 ms | 40 |
| Rust (rustc -O3) | [`ports/rust/solve.rs`](ports/rust/solve.rs) | 254 ms | 0,66 ms | 0,46 ms | 70 |
| Go | [`ports/go/solve.go`](ports/go/solve.go) | 2 556 ms (cache vide) | 1,26 ms | 0,88 ms | 228 |
| COBOL (GnuCOBOL 3.2, -O2) | [`ports/cobol/solve.cob`](ports/cobol/solve.cob) | 118 ms | 2,12 ms | 1,78 ms | 242 |
| Python 3.13 (`best.py`) | [`best.py`](best.py) | — | 10,81 ms | 9,95 ms | — |
| JavaScript (Node 24) | [`ports/javascript/solve.js`](ports/javascript/solve.js) | — | 24,46 ms | 20,91 ms | — |

**Comment on a mesuré.** Le temps compte tout le processus, du lancement à la sortie, sur l'input réel. Chaque langage a roulé 140 fois (7 rondes × 20), en alternant les langages à chaque ronde pour que le bruit de la machine touche tout le monde pareil. On a fait un réchauffement avant et **vérifié la sortie de chaque exécution** : 0 erreur. La compilation a été mesurée à part (5 fois, Go avec un cache vide). Machine : 8 cœurs, charge ≈ 0,2 au départ. Le script est [`bench/bench.py`](bench/bench.py) et les chiffres bruts sont dans [`bench/results.json`](bench/results.json).

**Ce qui limite vraiment.** Le calcul lui-même est minuscule : la version C, chronométrée de l'intérieur du programme, lit et résout le fichier en **≈ 11,5 µs**. Plus de 95 % du temps mesuré, c'est donc le **démarrage du processus** : chargeur dynamique, libc, runtime. C'est pour ça que l'assembleur gagne. C'est un binaire statique de 5,9 Ko qui fait seulement 7 appels système comptés par `strace -c` (`execve`, `open`, `read` ×2, `close`, `write` ×2), plus le `exit` final, là où C en fait 40, Rust 70 et Go ou COBOL plus de 220. Node et Python paient le démarrage de leur machine virtuelle. L'écart entre l'assembleur et C (0,14 ms contre 0,49 ms en médiane) est bien plus grand que la variation d'une exécution à l'autre.

**Le COBOL**, langage de 1959, compte les caisses dans une `TABLE-COMPTES` de 100 000 cases `OCCURS`, avec `PERFORM VARYING` pour les balayages. Il arrive quand même sous les 2,2 ms, devant Python et Node.

## Mauvais outil, bonne réponse

Trois solutions sans langage de programmation « normal », toutes vérifiées sur l'exemple et sur l'input :

1. **SQL pur dans SQLite** ([`wrong-tool/solve.sql`](wrong-tool/solve.sql)) : on importe les caisses dans une table, puis `GROUP BY` / `ORDER BY count(*) DESC LIMIT 3`. SQLite n'a pas de `PRODUCT()`, alors on multiplie les 3 rangées à la main avec `OFFSET`. 3,8 ms.
2. **Pipeline Unix des années 70** ([`wrong-tool/pipeline.sh`](wrong-tool/pipeline.sh)) : `grep | sort | uniq -c | sort -nr | head -3 | paste -sd'*'`, puis l'arithmétique du shell pour la multiplication. 5,9 ms.
3. **awk en une passe** ([`wrong-tool/oneliner.awk`](wrong-tool/oneliner.awk)) : 14 lignes, 1,2 ms. Plus rapide que le Go compilé, parce qu'awk démarre presque instantanément.

## Visualisation

- [`viz/jour01.gif`](viz/jour01.gif) (0,7 Mo, 108 images) : l'histogramme se remplit caisse par caisse. Une flèche blanche montre l'ID qu'on vient de lire et le compteur avance de 1 à 2 008. Ensuite, les 3 plus fréquents s'allument en **or** avec leur produit (★1), puis les 3 plus rares en **rouge** (★2).
- [`viz/jour01-apercu.png`](viz/jour01-apercu.png) : l'image finale, en aperçu.
- Le script est [`viz/make_viz.py`](viz/make_viz.py). Il recalcule les réponses lui-même et les affiche sur l'image.

![Aperçu final](viz/jour01-apercu.png)

## Chronologie (heure de Toronto)

| Heure | Étape |
|---|---|
| 0 h 00 | Sortie de l'énigme |
| 0 h 01 | La routine Grok Bot se réveille |
| 0 h 09 min 07 s | Énoncé et input lus, analyse du problème (histogramme, piège des égalités) |
| 0 h 09 | 3 candidates écrites, testées sur l'exemple, consensus sur l'input |
| **0 h 09 min 23 s** | **★1 soumise, acceptée du premier coup** |
| **0 h 09 min 38 s** | **★2 soumise, acceptée du premier coup** |
| 1ᵉʳ déc., 0 h 30 | Phase B : 6 ports (dont COBOL et assembleur), 3 solutions « mauvais outil », banc d'essai, animation, ce compte rendu |

## Reproduire

```sh
./verify.sh                 # toutes les solutions, sur l'exemple et sur l'input (20 vérifications)
python3 bench/bench.py      # banc d'essai complet (≈ 25 s)
python3 viz/make_viz.py     # régénère le GIF et l'aperçu
ports/asm/run.sh input.txt  # un langage à la fois (chaque dossier a son run.sh)
```

Les binaires compilés vont dans `/tmp`. L'input et l'énoncé ne sont pas publiés, comme Advent of Code le demande : il faut fournir les siens (`input.txt`, `example.txt`).
