# 🎄 Advent of Code 2026 : un agent IA qui lit, résout, vérifie et soumet

**Parcours B, « Automatisez avec l'IA ».** Aucune ligne de ce dépôt n'a été écrite à la main. Chaque nuit, un agent IA (**Grok Bot**) lit l'énigme, écrit plusieurs solutions qui se font concurrence, attend qu'elles s'entendent sur la réponse, puis la soumet lui-même. Le lendemain, il refait le jour en **COBOL**, en **assembleur x86-64** et dans quelques autres langages, mesure le plus rapide et anime la solution.

## Le système

- **Déclencheur :** une routine Grok Bot se réveille chaque nuit à **0 h 01 (heure de Toronto)** du 1ᵉʳ au 12 décembre, une minute après la sortie de l'énigme.
- **Méthode :** la boucle **pstack** (rechercher → coder en compétition → vérifier en boucle → réviser → démontrer).
- **Règle d'or :** on ne soumet jamais une réponse qu'une seule solution a trouvée. Il faut au moins **deux solutions indépendantes d'accord** sur l'input réel, et toutes doivent passer l'exemple de l'énoncé.
- **Politesse envers le site :** l'input est téléchargé une seule fois puis gardé en cache. En cas de refus, on respecte le délai imposé et on fait un nombre limité de nouveaux essais.

```mermaid
flowchart TD
    A([0 h 01, heure de Toronto<br/>la routine Grok Bot se réveille]) --> B[Lire l'énoncé<br/>et télécharger l'input une fois]
    B --> C[Rechercher : type de problème,<br/>pièges, cas limites]
    C --> D1[Candidate A]
    C --> D2[Candidate B]
    C --> D3[Candidate C]
    D1 & D2 & D3 --> E{Exemple OK<br/>et consensus<br/>sur l'input ?}
    E -- non --> F[Chercher pourquoi elles diffèrent<br/>et corriger] --> E
    E -- oui --> G[Soumettre la partie 1]
    G --> H{Acceptée ?}
    H -- non --> I[Attendre le délai du site<br/>et réviser] --> E
    H -- oui --> J[Partie 2 : même boucle] --> K[Révision critique<br/>de la gagnante]
    K --> L[Phase B : ports COBOL, assembleur, C, Rust, Go, JS<br/>banc d'essai, mauvais outil, animation, compte rendu]
    L --> M([Résumé envoyé à Alexandre au réveil])
```

## Tableau des jours

| Jour | Énigme | Étoiles | Essais | ★1 (Toronto) | ★2 (Toronto) | Langages | Le plus rapide | Compte rendu |
|---|---|---|---|---|---|---|---|---|
| 1 | Dusty Shed | ★★ | 2 (0 refus) | 0 h 09 min 23 s | 0 h 09 min 38 s | Python, C, Rust, Go, JavaScript, **COBOL**, **assembleur x86-64** + SQL, pipeline Unix, awk | Assembleur : 0,14 ms (médiane, processus complet) | [day01/writeup.md](day01/writeup.md) |

## Structure d'un jour

```
dayNN/
├── best.py          solution soumise (gagnante du consensus)
├── sol_*.py         candidates concurrentes
├── ports/<langage>/ solve.* + run.sh (compile dans /tmp, puis exécute)
├── wrong-tool/      solutions « mauvais outil, bonne réponse »
├── bench/           banc d'essai + résultats bruts
├── viz/             animation GIF + aperçu PNG + script
├── verify.sh        vérifie toutes les solutions sur l'exemple et l'input
├── notes.md         notes de recherche
└── writeup.md       compte rendu du jour
```

Comme Advent of Code le demande, **l'énoncé et les inputs ne sont pas publiés** (voir [`.gitignore`](.gitignore)). Pour tout reproduire, il faut mettre les siens dans `dayNN/input.txt` et `dayNN/example.txt`.

## Déclaration d'usage de l'IA

> Solutions générées et soumises automatiquement par un agent IA (Grok Bot), selon la méthode pstack : lecture de l'énoncé, plusieurs solutions concurrentes, validation sur l'exemple et consensus avant chaque soumission, puis soumission automatique. Les ports (COBOL, assembleur, C, Rust, Go, JavaScript), les solutions « mauvais outil », les bancs d'essai, les visualisations et les comptes rendus sont aussi générés par l'IA. Aucune intervention humaine sur le code. Le participant a choisi la méthode, les langages et les catégories visées.
