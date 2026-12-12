# 🎄 Advent of Code 2026

[Français](#francais) · [English](#english)

## 🚂 Le voyage de l'Avent de Claudia · Claudia's Advent journey

Chaque nuit, le train s'arrête dans le décor de l'énigme : [Claudia](https://claudia.gallery) descend, en habits de Noël, prête main-forte aux lutins et rapporte un petit souvenir qui ira décorer le sapin du wagon. Douze arrêts, comme les cases d'un calendrier de l'Avent. · Every night the train stops in that day's puzzle: Claudia steps off in her Christmas outfit, lends the elves a hand and brings back a small keepsake for the tree in her carriage. Twelve stops, like the doors of an Advent calendar.

<!-- tournee:debut -->
| Jour 1 · Dusty Shed | Jour 2 · Fulminating Farmland | Jour 3 · Foggy Forest | Jour 4 · Perilous Pier |
|:---:|:---:|:---:|:---:|
| [![Jour 1](day01/viz/claudia-jour01.png)](day01/README.md) | [![Jour 2](day02/viz/claudia-jour02.png)](day02/README.md) | [![Jour 3](day03/viz/claudia-jour03.png)](day03/README.md) | [![Jour 4](day04/viz/claudia-jour04.png)](day04/README.md) |

| Jour 5 · Rhythmic Factory | Jour 6 · Obscured Airfield | Jour 7 · Lava Flows | Jour 8 · Word Pass |
|:---:|:---:|:---:|:---:|
| [![Jour 5](day05/viz/claudia-jour05.png)](day05/README.md) | [![Jour 6](day06/viz/claudia-jour06.png)](day06/README.md) | [![Jour 7](day07/viz/claudia-jour07.png)](day07/README.md) | [![Jour 8](day08/viz/claudia-jour08.png)](day08/README.md) |

| Jour 9 · Peaceful Parlor | Jour 10 · Icy Expanse | Jour 11 · Sprawling Warehouse |
|:---:|:---:|:---:|
| [![Jour 9](day09/viz/claudia-jour09.png)](day09/README.md) | [![Jour 10](day10/viz/claudia-jour10.png)](day10/README.md) | [![Jour 11](day11/viz/claudia-jour11.png)](day11/README.md) |
<!-- tournee:fin -->


---

<a id="francais"></a>

## Français

### Un agent IA qui lit, résout, vérifie et soumet

**Parcours B, « Automatisez avec l'IA ».** Aucune ligne de ce dépôt n'a été écrite à la main. Chaque nuit, un agent IA (**Grok Bot**) lit l'énigme, écrit une solution Python rapide, la vérifie sur l'exemple de l'énoncé et la passe à des garde-fous (ou, en cas de doute, la fait confirmer par une deuxième solution indépendante), puis soumet la réponse lui-même. Une fois les étoiles obtenues, il refait le jour en **COBOL**, en **assembleur x86-64** et dans d'autres langages, mesure le plus rapide, anime la solution et rédige le [README du jour](day01/README.md), en français et en anglais.

### Le système

- **Réveil à 23 h 50** (heure de Toronto), la veille : la routine vérifie que le cookie AoC est encore valide, que les outils sont prêts et que GitHub répond.
- **Attente de minuit :** elle recharge la page du jour aux quelques secondes jusqu'à ce que l'énigme sorte.
- **Les étoiles d'abord, vite :** l'exemple et sa réponse sont **extraits automatiquement** de l'énoncé, avec un niveau de confiance ; une solution Python directe doit les retrouver. Le code est écrit dans un gabarit et lancé **en un seul appel** (`go`), sous **python3 et pypy3 en parallèle** (le premier fini gagne). En **mode solo**, elle est soumise dès que les **garde-fous** passent (exemple vérifié, réponse plausible, extraction fiable) ; sinon, **repli en course A/B** : une deuxième solution indépendante, et on ne soumet que si les deux s'entendent (si l'une plante ou ne finit pas dans une grâce de 5 s, la seule réponse valide est soumise). La partie 2 est enchaînée tout de suite. Un **chien de garde** arrête un solveur trop lent (20 s, puis 60 s, puis 180 s) sans rien soumettre : on change alors de prémisse au lieu d'attendre.
- **Soumission automatique** sous le compte du participant.
- **Publication sur GitHub avec un jour de décalage :** le jour N est commité tout de suite, mais n'est poussé qu'après minuit le lendemain, pour ne rien publier le jour même du casse-tête.
- **Phase B**, une fois les étoiles en poche : ports (COBOL, assembleur, C, Rust, Go, Java, JavaScript), solutions « mauvais outil, bonne réponse », visualisation, mesures de temps / CPU / mémoire, et le README bilingue du jour.
- **Politesse envers le site :** l'input est téléchargé une seule fois puis gardé en cache. En cas de refus, on respecte le délai imposé et on fait un nombre limité de nouveaux essais.

```mermaid
flowchart TD
    A([23 h 50, heure de Toronto<br/>réveil et vérifications]) --> S[Synchro de l'horloge<br/>avec le serveur AoC]
    S --> B[Départ visé :<br/>minuit serveur pile]
    B --> C[Énoncé et input<br/>en main dès la sortie]
    C --> X[Extraction automatique<br/>de l'exemple et de sa réponse<br/>avec un niveau de confiance]
    X --> W[Écriture du code et lancement<br/>en un seul appel : go]
    W --> D1[Solveur A : Python direct<br/>python3 et pypy3 en parallèle,<br/>validé sur l'exemple]
    D1 --> WD{Chien de garde :<br/>réponse avant le délai ?<br/>20 s, puis 60 s, puis 180 s}
    WD -- oui --> GF{Mode solo :<br/>garde-fous OK ?<br/>exemple, plausibilité,<br/>extraction fiable}
    WD -- non, rien soumis --> NW[Changer de prémisse<br/>A*, mémo, maths, bornes…<br/>et délai suivant] -.-> W
    GF -- oui --> H[Soumission automatique<br/>réponse de A]
    GF -- non --> R[Repli : course A/B<br/>solveur B indépendant,<br/>python3 et pypy3 aussi]
    R --> F{Même réponse<br/>sur l'input ?}
    F -- non --> G[Trouver la cause<br/>et corriger] --> F
    F -->|"un seul solveur valide :<br/>l'autre a planté ou dépassé<br/>la grâce de 5 s"| H
    F -- oui --> H
    H --> P{Partie 1 ?}
    P -- oui --> P2[Partie 2 enchaînée :<br/>énoncé chargé tout de suite]
    P2 -. même boucle .-> X
    P -- non, jour complet --> I[Publication GitHub<br/>du jour précédent<br/>un jour de décalage]
    I --> J1[Commande de la scène<br/>à Claudia 🚂]
    I --> J[Phase B : ports COBOL, ASM, Java, etc.<br/>mesures CPU et mémoire, mauvais outil,<br/>visualisation, README du jour]
    J1 -.-> K
    J --> K([Résumé envoyé à Alexandre])
```

### Tableau des jours

| Jour | Énigme | Étoiles | Essais | ★1 (Toronto) | ★2 (Toronto) | Langages | Le plus rapide | Le plus économe | Compte rendu |
|---|---|---|---|---|---|---|---|---|---|
| 1 | Dusty Shed | ★★ | 2 (0 refus) | 0 h 09 min 23 s | 0 h 09 min 38 s | Python, C, Rust, Go, Java, JavaScript, **COBOL**, **assembleur x86-64** + SQL, pipeline Unix, awk | Assembleur : 0,31 ms écoulé, 0,23 ms CPU, 680 KiB RSS (médianes, processus complet) | Assembleur : 680 KiB RSS max | [day01/README.md](day01/README.md) |
| 2 | Fulminating Farmland | ★★ | 2 (1 + 1, 0 refus) | 0 h 00 min 12 s | 0 h 00 min 25 s | Python, C, Rust, Go, Java, JavaScript, **COBOL**, **assembleur x86-64** + SQL (CTE récursives), pipeline Unix + regex, awk | Assembleur : 0,26 ms écoulé, 0,18 ms CPU (médianes, processus complet) ; Java dernier (23,80 ms) mais 1,52 µs en calcul seul | Assembleur : 680 KiB RSS max | [day02/README.md](day02/README.md) |
| 3 | Foggy Forest | ★★ | 2 (1 + 1, 0 refus) | 0 h 00 min 16 s | 0 h 00 min 38 s | Python, C, Rust, Go, Java, JavaScript, **COBOL**, **assembleur x86-64** + SQL (auto-jointure à 4), awk | Assembleur : 2,13 ms écoulé, 1,97 ms CPU (médianes, processus complet) ; Java 5ᵉ sur 10 (31,80 ms), 2,49 ms en calcul seul (C : 1,93 ms) | Assembleur : 680 KiB RSS max | [day03/README.md](day03/README.md) |
| 4 | Perilous Pier | ★★ | 2 (1 + 1, 0 refus) | 0 h 00 min 15 s | 0 h 00 min 28 s | Python, C, Rust, Go, Java, JavaScript, **COBOL**, **assembleur x86-64** + regex à rétro-référence (perl), SQL (auto-jointure par clé primaire), awk | Assembleur : 0,61 ms écoulé, 0,52 ms CPU (médianes, processus complet) ; Java 10ᵉ sur 11 (27,52 ms), 299 µs en calcul seul (C : 252 µs) | Assembleur : 680 KiB RSS max | [day04/README.md](day04/README.md) |
| 5 | Rhythmic Factory | ★★ | 2 (1 + 1, 0 refus) | 0 h 00 min 14 s | 0 h 00 min 22 s | Python, C, Rust, Go, Java, JavaScript, **COBOL**, **assembleur x86-64** + SQL (CTE récursive en UNION), awk, jq | Assembleur : 0,78 ms écoulé, 0,68 ms CPU (médianes, processus complet) ; Java 7ᵉ sur 11 (27,69 ms), 463 µs en calcul seul (C : 409 µs, Rust : 302 µs) | Assembleur : 680 KiB RSS max | [day05/README.md](day05/README.md) |
| 6 | Obscured Airfield | ★★ | 2 (1 + 1, 0 refus) | 0 h 00 min 13 s | 0 h 00 min 31 s | Python, C, Rust, Go, Java, JavaScript, **COBOL**, **assembleur x86-64** + SQL (CTE récursives « tout droit »), awk | Assembleur : 0,41 ms écoulé, 0,34 ms CPU (médianes, processus complet) ; Java 9ᵉ sur 10 (31,39 ms), 100 µs en calcul seul, 3ᵉ (C : 68 µs, Rust : 97 µs) | Assembleur : 680 KiB RSS max | [day06/README.md](day06/README.md) |
| 7 | Lava Flows | ★★ | 2 (1 + 1, 0 refus) | 0 h 00 min 14 s | 0 h 00 min 56 s | Python, C, Rust, Go, Java, JavaScript, **COBOL**, **assembleur x86-64** + SQL (CTE récursive + trigger récursif : Gauss–Jordan), awk | Assembleur : 1,90 ms écoulé, 1,73 ms CPU (médianes, processus complet ; C à 2,09 ms, dans le bruit) ; Java 8ᵉ sur 10 (53,17 ms), 964 µs en calcul seul, 4ᵉ à égalité avec Go (C : 466 µs, Rust : 649 µs) | Assembleur : 1 408 KiB RSS max | [day07/README.md](day07/README.md) |
| 8 | Word Pass | ★★ | 2 (1 + 1, 0 refus) | 0 h 00 min 08 s | 0 h 00 min 19 s | Python, C, Rust, Go, Java, JavaScript, **COBOL**, **assembleur x86-64** + SQL (CTE récursive : un état de remontée par ligne), awk | Assembleur : 0,28 ms écoulé, 0,20 ms CPU (médianes, processus complet ; C à 0,60 ms) ; Java 10ᵉ sur 11 (29,13 ms), 1,31 µs en calcul seul, à égalité avec Rust et Go (C : 0,96 µs) | Assembleur : 688 KiB RSS max | [day08/README.md](day08/README.md) |
| 9 | Peaceful Parlor | ★★ | 2 (1 + 1, 0 refus) | 0 h 00 min 41 s | 0 h 01 min 24 s | Python, C, Rust, Go, Java, JavaScript, **COBOL**, **assembleur x86-64** + SQL (CTE récursive : un balayage de déduction par ligne, partie 1), awk (deux parties) | Assembleur : 5,39 ms écoulé, 5,16 ms CPU (médianes, processus complet ; Rust 6,02 ms, C 6,19 ms : ici le calcul pèse ~5 ms) ; Java 6ᵉ sur 11 (46,63 ms), 5,05 ms en calcul seul, 2ᵉ, devant le C (Rust : 4,85 ms, C : 5,20 ms) | Assembleur : 896 KiB RSS max | [day09/README.md](day09/README.md) |
| 10 | Icy Expanse | ★★ | 2 (1 + 1, 0 refus) | 0 h 00 min 16 s | 0 h 11 min 53 s | Python, C, Rust, Go, Java, JavaScript, **COBOL**, **assembleur x86-64** + SQL (CTE récursives : marche sans retour dans des labyrinthes-arbres, partie 1), awk (deux parties) | C : 29,38 ms écoulé, 29,30 ms CPU (médianes, processus complet ; assembleur 33,20 ms, Rust 33,87 ms : ici le calcul pèse ~20 ms, l'assembleur n'est pas premier) ; Java 7ᵉ sur 11 (179,75 ms), 31,71 ms en calcul seul, 4ᵉ (C : 20,78 ms, Rust : 24,92 ms, Go : 26,48 ms) | Assembleur : 15 360 KiB RSS max (le SQL, partie 1 seulement : 6 350 KiB) | [day10/README.md](day10/README.md) |
| 11 | Sprawling Warehouse | ★★ | 2 (1 + 1, 0 refus) | 0 h 00 min 11 s | 0 h 03 min 32 s | Python, C, Rust, Go, Java, JavaScript, **COBOL**, **assembleur x86-64** + awk (deux parties) | Rust : 12,48 ms écoulé, 12,39 ms CPU (médianes, processus complet) ; Java 5ᵉ sur 10 (149,95 ms), 10,49 ms en calcul seul, 2ᵉ (Rust : 9,71 ms) | Assembleur : 2 816 KiB RSS max | [day11/README.md](day11/README.md) |

### Structure d'un jour

```
dayNN/
├── best.py          solution finale (la soumise, ou sa version révisée en phase B)
├── sol_*.py         candidates concurrentes
├── ports/<langage>/ solve.* + run.sh (compile dans /tmp, puis exécute)
├── wrong-tool/      solutions « mauvais outil, bonne réponse »
├── bench/           banc d'essai + résultats bruts
├── viz/             animation GIF + aperçu PNG + script
├── verify.sh        vérifie toutes les solutions sur l'exemple et l'input
├── notes.md         notes de recherche
└── README.md        compte rendu du jour, en français puis en anglais
```

Comme Advent of Code le demande, **l'énoncé et les inputs ne sont pas publiés** (voir [`.gitignore`](.gitignore)). Pour tout reproduire, il faut mettre les siens dans `dayNN/input.txt` et `dayNN/example.txt`.

### Déclaration d'usage de l'IA

> Solutions générées et soumises automatiquement par un agent IA (Grok Bot) : lecture de l'énoncé, code Python validé sur l'exemple, puis soumission. Aucune intervention humaine sur le code.

Les ports (COBOL, assembleur, C, Rust, Go, Java, JavaScript), les solutions « mauvais outil », les bancs d'essai, les visualisations et les comptes rendus sont aussi générés par l'IA. Le participant a choisi la méthode, les langages et les catégories visées.

En phase B, l'agent fait aussi une révision critique de la solution soumise. Quand il trouve mieux, la version révisée devient `best.py` et la soumise reste à côté (jour 2 : `sol_a.py` soumise, `best.py` révisée ; jour 3 et jour 4 : `sol_a.py` et `sol2_a.py` soumises, `best.py` révisée ; jour 5 et jour 6 : `solve_a.py` soumise, `best.py` révisée ; jour 7 : `solve_a.py` soumise pour la partie 1, `solve_b.py` pour la partie 2 en repli A/B, `best.py` révisée ; jour 8 : `solve_a.py` soumise pour les deux parties, confirmée par `solve_b.py` en partie 2, `best.py` révisée ; jour 9 : `solve_a.py` soumise pour les deux parties, confirmée par `solve_b.py` en partie 1 (planté en partie 2, réparé en phase B), `best.py` révisée ; jour 10 : `solve_a.py` soumise en partie 1 et `solve_b.py` en partie 2, chacune confirmée par l'autre, `best.py` révisée ; jour 11 : `solve_a.py` soumise pour les deux parties, `solve_b.py` réécrit en phase B comme approche indépendante, `best.py` révisée). Les réponses ne changent pas, et rien n'est resoumis.

---

<a id="english"></a>

## English

### An AI agent that reads, solves, verifies and submits

**Track B, "Automate with AI".** No line in this repository was written by hand. Each night, an AI agent (**Grok Bot**) reads the puzzle, writes a fast Python solution, checks it on the puzzle's example and runs it through guardrails (or, when in doubt, has it confirmed by a second independent solution), then submits the answer itself. Once the stars are in, it redoes the day in **COBOL**, **x86-64 assembly**, **Java** and a few other languages, measures wall time, CPU and memory, animates the solution and writes the [day README](day01/README.md), in French and in English.

### The system

- **Wake-up at 23:50** (America/Toronto), the evening before: the routine checks that the AoC cookie is still valid, that the tools are ready and that GitHub responds.
- **Wait for midnight:** it reloads the day's page every few seconds until the puzzle appears.
- **Stars first, quickly:** the example and its answer are **extracted automatically** from the statement, with a confidence level; a straightforward Python solution must reproduce them. The code is written into a template and launched **in a single call** (`go`), under **python3 and pypy3 in parallel** (first to finish wins). In **solo mode**, it is submitted as soon as the **guardrails** pass (example checked, plausible answer, reliable extraction); otherwise it **falls back to an A/B race**: a second independent solution, and nothing is submitted unless both agree (if one crashes or doesn't finish within a 5 s grace period, the only valid answer is submitted). Part 2 is chained right after. A **watchdog** stops a solver that is too slow (20 s, then 60 s, then 180 s) without submitting anything: the premise is then changed instead of waiting.
- **Automatic submission** under the participant's account.
- **GitHub publication with a one-day delay:** day N is committed right away, but is only pushed after midnight the following day, so that complete solutions are never published on the puzzle's own day.
- **Phase B**, once the stars are secured: ports (COBOL, assembly, C, Rust, Go, Java, JavaScript), "wrong tool, right answer" solutions, visualization, wall / CPU / memory measurements, and the day's bilingual README.
- **Courtesy to the site:** the input is downloaded once and then cached. On a rejection, the required wait is respected and only a limited number of further attempts are made.

```mermaid
flowchart TD
    A([23:50 America/Toronto<br/>wake-up and checks]) --> S[Clock sync<br/>with the AoC server]
    S --> B[Planned start:<br/>server midnight sharp]
    B --> C[Statement and input<br/>downloaded on release]
    C --> X[Automatic extraction<br/>of the example and its answer<br/>with a confidence level]
    X --> W[Code written and launched<br/>in a single call: go]
    W --> D1[Solver A: direct Python<br/>python3 and pypy3 in parallel,<br/>validated on the example]
    D1 --> WD{Watchdog:<br/>answer before the timeout?<br/>20 s, then 60 s, then 180 s}
    WD -- yes --> GF{Solo mode:<br/>guardrails OK?<br/>example, plausibility,<br/>reliable extraction}
    WD -- no, nothing submitted --> NW[Change premise<br/>A*, memo, maths, bounds…<br/>and next timeout] -.-> W
    GF -- yes --> H[Automatic submission<br/>A's answer]
    GF -- no --> R[Fallback: A/B race<br/>independent solver B,<br/>python3 and pypy3 too]
    R --> F{Same answer<br/>on the input?}
    F -- no --> G[Find the cause<br/>and fix] --> F
    F -->|"only one valid solver:<br/>the other crashed or missed<br/>the 5 s grace period"| H
    F -- yes --> H
    H --> P{Part 1?}
    P -- yes --> P2[Part 2 chained:<br/>statement loaded right away]
    P2 -. same loop .-> X
    P -- no, day complete --> I[Publish the previous day<br/>on GitHub<br/>one-day delay]
    I --> J1[Order the scene<br/>from Claudia 🚂]
    I --> J[Phase B: COBOL, ASM, Java, and other ports<br/>CPU and memory benchmarks, wrong tool,<br/>visualization, day README]
    J1 -.-> K
    J --> K([Summary sent to Alexandre])
```

### Day-by-day table

| Day | Puzzle | Stars | Attempts | ★1 (Toronto) | ★2 (Toronto) | Languages | Fastest | Leanest | Write-up |
|---|---|---|---|---|---|---|---|---|---|
| 1 | Dusty Shed | ★★ | 2 (0 rejected) | 00:09:23 | 00:09:38 | Python, C, Rust, Go, Java, JavaScript, **COBOL**, **x86-64 assembly** + SQL, Unix pipeline, awk | Assembly: 0.31 ms wall, 0.23 ms CPU, 680 KiB RSS (medians, full process) | Assembly: 680 KiB max RSS | [day01/README.md](day01/README.md) |
| 2 | Fulminating Farmland | ★★ | 2 (1 + 1, 0 rejected) | 00:00:12 | 00:00:25 | Python, C, Rust, Go, Java, JavaScript, **COBOL**, **x86-64 assembly** + SQL (recursive CTEs), Unix pipeline + regex, awk | Assembly: 0.26 ms wall, 0.18 ms CPU (medians, full process); Java last (23.80 ms) but 1.52 µs compute only | Assembly: 680 KiB max RSS | [day02/README.md](day02/README.md) |
| 3 | Foggy Forest | ★★ | 2 (1 + 1, 0 rejected) | 00:00:16 | 00:00:38 | Python, C, Rust, Go, Java, JavaScript, **COBOL**, **x86-64 assembly** + SQL (four-way self-join), awk | Assembly: 2.13 ms wall, 1.97 ms CPU (medians, full process); Java 5th of 10 (31.80 ms), 2.49 ms compute only (C: 1.93 ms) | Assembly: 680 KiB max RSS | [day03/README.md](day03/README.md) |
| 4 | Perilous Pier | ★★ | 2 (1 + 1, 0 rejected) | 00:00:15 | 00:00:28 | Python, C, Rust, Go, Java, JavaScript, **COBOL**, **x86-64 assembly** + back-reference regex (perl), SQL (primary-key self-join), awk | Assembly: 0.61 ms wall, 0.52 ms CPU (medians, full process); Java 10th of 11 (27.52 ms), 299 µs compute only (C: 252 µs) | Assembly: 680 KiB max RSS | [day04/README.md](day04/README.md) |
| 5 | Rhythmic Factory | ★★ | 2 (1 + 1, 0 rejected) | 00:00:14 | 00:00:22 | Python, C, Rust, Go, Java, JavaScript, **COBOL**, **x86-64 assembly** + SQL (recursive CTE with UNION), awk, jq | Assembly: 0.78 ms wall, 0.68 ms CPU (medians, full process); Java 7th of 11 (27.69 ms), 463 µs compute only (C: 409 µs, Rust: 302 µs) | Assembly: 680 KiB max RSS | [day05/README.md](day05/README.md) |
| 6 | Obscured Airfield | ★★ | 2 (1 + 1, 0 rejected) | 00:00:13 | 00:00:31 | Python, C, Rust, Go, Java, JavaScript, **COBOL**, **x86-64 assembly** + SQL ("straight ahead" recursive CTEs), awk | Assembly: 0.41 ms wall, 0.34 ms CPU (medians, full process); Java 9th of 10 (31.39 ms), 100 µs compute only, 3rd (C: 68 µs, Rust: 97 µs) | Assembly: 680 KiB max RSS | [day06/README.md](day06/README.md) |
| 7 | Lava Flows | ★★ | 2 (1 + 1, 0 rejected) | 00:00:14 | 00:00:56 | Python, C, Rust, Go, Java, JavaScript, **COBOL**, **x86-64 assembly** + SQL (recursive CTE + recursive trigger: Gauss–Jordan), awk | Assembly: 1.90 ms wall, 1.73 ms CPU (medians, full process; C at 2.09 ms, within noise); Java 8th of 10 (53.17 ms), 964 µs compute only, 4th, tied with Go (C: 466 µs, Rust: 649 µs) | Assembly: 1,408 KiB max RSS | [day07/README.md](day07/README.md) |
| 8 | Word Pass | ★★ | 2 (1 + 1, 0 rejected) | 00:00:08 | 00:00:19 | Python, C, Rust, Go, Java, JavaScript, **COBOL**, **x86-64 assembly** + SQL (recursive CTE: one walk-back state per row), awk | Assembly: 0.28 ms wall, 0.20 ms CPU (medians, full process; C at 0.60 ms); Java 10th of 11 (29.13 ms), 1.31 µs compute only, tied with Rust and Go (C: 0.96 µs) | Assembly: 688 KiB max RSS | [day08/README.md](day08/README.md) |
| 9 | Peaceful Parlor | ★★ | 2 (1 + 1, 0 rejected) | 00:00:41 | 00:01:24 | Python, C, Rust, Go, Java, JavaScript, **COBOL**, **x86-64 assembly** + SQL (recursive CTE: one deduction sweep per row, part 1), awk (both parts) | Assembly: 5.39 ms wall, 5.16 ms CPU (medians, full process; Rust 6.02 ms, C 6.19 ms: here the computation weighs ~5 ms); Java 6th of 11 (46.63 ms), 5.05 ms compute only, 2nd, ahead of C (Rust: 4.85 ms, C: 5.20 ms) | Assembly: 896 KiB max RSS | [day09/README.md](day09/README.md) |
| 10 | Icy Expanse | ★★ | 2 (1 + 1, 0 rejected) | 00:00:16 | 00:11:53 | Python, C, Rust, Go, Java, JavaScript, **COBOL**, **x86-64 assembly** + SQL (recursive CTEs: no-backtrack walks in tree mazes, part 1), awk (both parts) | C: 29.38 ms wall, 29.30 ms CPU (medians, full process; assembly 33.20 ms, Rust 33.87 ms: here the computation weighs ~20 ms, assembly is not first); Java 7th of 11 (179.75 ms), 31.71 ms compute only, 4th (C: 20.78 ms, Rust: 24.92 ms, Go: 26.48 ms) | Assembly: 15,360 KiB max RSS (SQL, part 1 only: 6,350 KiB) | [day10/README.md](day10/README.md) |
| 11 | Sprawling Warehouse | ★★ | 2 (1 + 1, 0 rejected) | 00:00:11 | 00:03:32 | Python, C, Rust, Go, Java, JavaScript, **COBOL**, **x86-64 assembly** + awk (both parts) | Rust: 12.48 ms wall, 12.39 ms CPU (medians, full process); Java 5th of 10 (149.95 ms), 10.49 ms compute only, 2nd (Rust: 9.71 ms) | Assembly: 2,816 KiB max RSS | [day11/README.md](day11/README.md) |

### Layout of a day

```
dayNN/
├── best.py          final solution (the submitted one, or its phase B revision)
├── sol_*.py         competing candidates
├── ports/<lang>/    solve.* + run.sh (build in /tmp, then run)
├── wrong-tool/      "wrong tool, right answer" solutions
├── bench/           benchmark + raw results
├── viz/             GIF animation + PNG preview + script
├── verify.sh        checks every solution on the example and the input
├── notes.md         research notes
└── README.md        write-up for the day, in French then in English
```

As Advent of Code requests, **the puzzle statement and the inputs are not published** (see [`.gitignore`](.gitignore)). To reproduce everything, you need to provide your own in `dayNN/input.txt` and `dayNN/example.txt`.

### AI-use declaration

> Solutions generated and submitted automatically by an AI agent (Grok Bot): the puzzle is read, Python code is validated against the example, then the answer is submitted. No human intervention on the code.

The ports (COBOL, assembly, C, Rust, Go, Java, JavaScript), the "wrong tool" solutions, the benchmarks, the visualizations and the write-ups are also generated by the AI. The participant chose the method, the languages and the prize categories being targeted.

In phase B, the agent also does a critical review of the submitted solution. When it finds something better, the revised version becomes `best.py` and the submitted one stays alongside (day 2: `sol_a.py` submitted, `best.py` revised; days 3 and 4: `sol_a.py` and `sol2_a.py` submitted, `best.py` revised; days 5 and 6: `solve_a.py` submitted, `best.py` revised; day 7: `solve_a.py` submitted for part 1, `solve_b.py` for part 2 in the A/B fallback, `best.py` revised; day 8: `solve_a.py` submitted for both parts, confirmed by `solve_b.py` in part 2, `best.py` revised; day 9: `solve_a.py` submitted for both parts, confirmed by `solve_b.py` in part 1 (crashed in part 2, repaired in phase B), `best.py` revised; day 10: `solve_a.py` submitted in part 1 and `solve_b.py` in part 2, each confirmed by the other, `best.py` revised; day 11: `solve_a.py` submitted for both parts, `solve_b.py` rewritten in phase B as an independent approach, `best.py` revised). The answers don't change, and nothing is resubmitted.
