# 🎄 Advent of Code 2026

[Français](#francais) · [English](#english)

## 🚂 Le voyage de l'Avent de Claudia · Claudia's Advent journey

Chaque nuit, le train s'arrête dans le décor de l'énigme : [Claudia](https://claudia.gallery) descend, en habits de Noël, prête main-forte aux lutins et rapporte un petit souvenir qui ira décorer le sapin du wagon. Douze arrêts, comme les cases d'un calendrier de l'Avent. · Every night the train stops in that day's puzzle: Claudia steps off in her Christmas outfit, lends the elves a hand and brings back a small keepsake for the tree in her carriage. Twelve stops, like the doors of an Advent calendar.

<!-- tournee:debut -->
| Jour 1 · Dusty Shed | Jour 2 · Fulminating Farmland | Jour 3 · Foggy Forest | Jour 4 · Perilous Pier |
|:---:|:---:|:---:|:---:|
| [![Jour 1](day01/viz/claudia-jour01.png)](day01/README.md) | [![Jour 2](day02/viz/claudia-jour02.png)](day02/README.md) | [![Jour 3](day03/viz/claudia-jour03.png)](day03/README.md) | [![Jour 4](day04/viz/claudia-jour04.png)](day04/README.md) |

| Jour 5 · Rhythmic Factory |
|:---:|
| [![Jour 5](day05/viz/claudia-jour05.png)](day05/README.md) |
<!-- tournee:fin -->


---

<a id="francais"></a>

## Français

### Un agent IA qui lit, résout, vérifie et soumet

**Parcours B, « Automatisez avec l'IA ».** Aucune ligne de ce dépôt n'a été écrite à la main. Chaque nuit, un agent IA (**Grok Bot**) lit l'énigme, écrit une solution Python rapide, la fait confirmer par une deuxième solution indépendante, puis soumet la réponse lui-même. Une fois les étoiles obtenues, il refait le jour en **COBOL**, en **assembleur x86-64** et dans d'autres langages, mesure le plus rapide, anime la solution et rédige le [README du jour](day01/README.md), en français et en anglais.

### Le système

- **Réveil à 23 h 50** (heure de Toronto), la veille : la routine vérifie que le cookie AoC est encore valide, que les outils sont prêts et que GitHub répond.
- **Attente de minuit :** elle recharge la page du jour aux quelques secondes jusqu'à ce que l'énigme sorte.
- **Les étoiles d'abord, vite :** une solution Python directe, validée sur l'exemple, puis une **vérification croisée** par une deuxième solution indépendante. On ne soumet que si les deux s'entendent. La partie 2 suit tout de suite.
- **Soumission automatique** sous le compte du participant.
- **Publication sur GitHub avec un jour de décalage :** le jour N est commité tout de suite, mais n'est poussé qu'après minuit le lendemain, pour ne rien publier le jour même du casse-tête.
- **Phase B**, une fois les étoiles en poche : ports (COBOL, assembleur, C, Rust, Go, Java, JavaScript), solutions « mauvais outil, bonne réponse », visualisation, mesures de temps / CPU / mémoire, et le README bilingue du jour.
- **Politesse envers le site :** l'input est téléchargé une seule fois puis gardé en cache. En cas de refus, on respecte le délai imposé et on fait un nombre limité de nouveaux essais.

```mermaid
flowchart TD
    A([23 h 50, heure de Toronto<br/>réveil et vérifications]) --> S[Synchro de l'horloge<br/>avec le serveur AoC]
    S --> B[Départ visé :<br/>minuit serveur + 0,3 s]
    B --> C[Énoncé et input<br/>en main dès la sortie]
    C --> D1[Solveur A : Python direct<br/>validé sur l'exemple]
    C --> D2[Solveur B : approche indépendante<br/>autre méthode, souvent pypy]
    D1 & D2 --> F{Course A/B :<br/>même réponse sur l'input ?}
    F -- non --> G[Trouver la cause<br/>et corriger] --> F
    F -- oui --> H[Soumission automatique<br/>réponse du premier arrivé]
    H --> P{Partie 1 ?}
    P -- oui --> P2[Énoncé de la partie 2<br/>chargé tout de suite]
    P2 -. nouvelle course .-> C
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

En phase B, l'agent fait aussi une révision critique de la solution soumise. Quand il trouve mieux, la version révisée devient `best.py` et la soumise reste à côté (jour 2 : `sol_a.py` soumise, `best.py` révisée ; jour 3 et jour 4 : `sol_a.py` et `sol2_a.py` soumises, `best.py` révisée ; jour 5 : `solve_a.py` soumise, `best.py` révisée). Les réponses ne changent pas, et rien n'est resoumis.

---

<a id="english"></a>

## English

### An AI agent that reads, solves, verifies and submits

**Track B, "Automate with AI".** No line in this repository was written by hand. Each night, an AI agent (**Grok Bot**) reads the puzzle, writes a fast Python solution, has it confirmed by a second independent solution, then submits the answer itself. Once the stars are in, it redoes the day in **COBOL**, **x86-64 assembly**, **Java** and a few other languages, measures wall time, CPU and memory, animates the solution and writes the [day README](day01/README.md), in French and in English.

### The system

- **Wake-up at 23:50** (America/Toronto), the evening before: the routine checks that the AoC cookie is still valid, that the tools are ready and that GitHub responds.
- **Wait for midnight:** it reloads the day's page every few seconds until the puzzle appears.
- **Stars first, quickly:** a straightforward Python solution, validated on the example, then a **cross-check** by a second independent solution. Nothing is submitted unless both agree. Part 2 follows immediately.
- **Automatic submission** under the participant's account.
- **GitHub publication with a one-day delay:** day N is committed right away, but is only pushed after midnight the following day, so that complete solutions are never published on the puzzle's own day.
- **Phase B**, once the stars are secured: ports (COBOL, assembly, C, Rust, Go, Java, JavaScript), "wrong tool, right answer" solutions, visualization, wall / CPU / memory measurements, and the day's bilingual README.
- **Courtesy to the site:** the input is downloaded once and then cached. On a rejection, the required wait is respected and only a limited number of further attempts are made.

```mermaid
flowchart TD
    A([23:50 America/Toronto<br/>wake-up and checks]) --> S[Clock sync<br/>with the AoC server]
    S --> B[Planned start:<br/>server midnight + 0.3 s]
    B --> C[Statement and input<br/>downloaded on release]
    C --> D1[Solver A: direct Python<br/>validated on the example]
    C --> D2[Solver B: independent approach<br/>other method, often pypy]
    D1 & D2 --> F{A/B race:<br/>same answer on the input?}
    F -- no --> G[Find the cause<br/>and fix] --> F
    F -- yes --> H[Automatic submission<br/>first finisher's answer]
    H --> P{Part 1?}
    P -- yes --> P2[Part 2 statement<br/>loaded right away]
    P2 -. new race .-> C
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

In phase B, the agent also does a critical review of the submitted solution. When it finds something better, the revised version becomes `best.py` and the submitted one stays alongside (day 2: `sol_a.py` submitted, `best.py` revised; days 3 and 4: `sol_a.py` and `sol2_a.py` submitted, `best.py` revised; day 5: `solve_a.py` submitted, `best.py` revised). The answers don't change, and nothing is resubmitted.
