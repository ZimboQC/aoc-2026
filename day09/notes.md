# Jour 9 — Peaceful Parlor

- Type : déduction sur une grille (comme un Slitherlink / Masyu sans indices), puis boucle hamiltonienne.
- Input : grille de 140 × 140 tuiles. `#` obstruction (604), `.` trace endommagée (13 236), traces
  intactes `| - F 7 L J` (5 760). 18 996 cases non-#, 38 920 arêtes entre cases voisines.
- Règle : chaque trace connecte exactement 2 directions (pas de T) ; une case connecte vers sa
  voisine ssi la voisine connecte en retour ; le bord et les # ne connectent à rien.
- Coût : `|` 2, `-` 3, `F` 5, `7` 7, `L` 11, `J` 13, multiplié par (1 + ligne + 1000 × colonne),
  lignes et colonnes comptées à partir de 0.
- Partie 1 : somme sur les cases dont la forme est **forcée** (intactes + déduites). 16 999 cases
  connues (11 239 déduites), 1 997 restent inconnues. Réponse 7976009703.
- Partie 2 : compléter toutes les cases pour former **une seule** boucle fermée qui passe par toutes
  les cases non-#. Réponse 8752893467.

## Approche (best.py)

On raisonne sur les **arêtes**, pas sur les formes : arête inconnue / coupée / posée. Une forme n'est
que le choix de 2 arêtes sur 4.

- Partie 1 : règle « exactement 2 sur 4 » propagée avec une file jusqu'au point fixe (2 posées →
  le reste coupé ; posées + inconnues = 2 → tout posé). C'est la cohérence d'arcs de l'énoncé.
  **Piège :** il faut d'abord passer sur **chaque** case ; un coin dont toutes les arêtes sont
  inconnues n'est jamais touché par la file. La première version de best.py l'oubliait et donnait
  7974622693 (le grand exemple sortait 1654792 au lieu de 1853455 : c'est lui qui l'a attrapé).
- Partie 2 : même propagation + **règle anti-boucle prématurée**. Pour chaque bout de chemin, on garde
  l'autre bout (`fin[x]`). Poser a–b relie deux chemins dont les bouts extérieurs ea, eb deviennent
  les bouts du nouveau chemin ; si ea et eb sont voisins et que le chemin ne couvre pas encore toutes
  les cases, l'arête ea–eb est coupée (elle fermerait une petite boucle). Fermer une boucle n'est
  permis qu'à la toute dernière arête.
- **Sur l'input, cette propagation résout tout** : 0 arête inconnue, 1 seul nœud de recherche. Une
  recherche avec retour arrière (première arête inconnue : posée, puis coupée) reste en filet de
  sécurité pour les plans qui en auraient besoin (les plans aléatoires ambigus de tests/gen.py).
- Unicité : la recherche exhaustive (limite 2 solutions) ne trouve qu'une boucle, sur l'input comme
  sur les trois exemples. La propagation seule ne fait que des déductions forcées : la boucle trouvée
  est LA boucle.
- Temps : ~0,14 s pour le processus complet en CPython (les deux parties), contre 4,8 s pour z3.

## Course de la nuit

- Énoncé affiché à 00:00:00.116. **Extraction automatique en confiance BASSE** : l'énoncé contient
  trois réponses d'exemple (290521, 50104, 1853455) et l'extracteur a associé **1853455** (celle du
  grand exemple) au petit exemple. Confiance basse → pas de mode solo, **repli en course A/B**.
- Tour de l'agent en partie 1 ≈ 34,6 s : l'énoncé allégé cachait les règles de déduction, il a fallu
  relire l'énoncé complet.
- Premier lancement (00:00:34.7) : A et B donnent 290521 sur l'exemple, l'assertion attend 1853455 →
  **les deux refusés, rien soumis** (le garde-fou a joué son rôle : le code était juste, l'attendu
  faux). EXPECT[1] corrigé à 290521, relance à 00:00:40.6.
  - A : cohérence d'arcs sur les domaines de formes (ensembles de masques). 229 ms (python3 gagne).
  - B : propagation sur les arêtes, règle « exactement 2 sur 4 ». 456 ms.
  - Concordent → **★1 à 00:00:41.265 (41,3 s après minuit)**, 1re tentative.
- Partie 2 : même problème d'association, EXPECT[2] corrigé à 662985 (exemple 6 × 6 de la partie 2).
  - A : z3, `PbEq` « exactement 2 » par case + coupes de sous-tours paresseuses (`Or` des arêtes qui
    sortent de chaque composante), 4,76 s.
  - B : `scipy.optimize.milp` avec coupes de sous-tours : **planté** (`ModuleNotFoundError: scipy`
    pour python3 ; pypy3 écarté d'office à cause de numpy/scipy).
  - A seul soumis après la grâce de 5 s → **★2 à 00:01:23.972 (1 min 24,0 s après minuit)**,
    1re tentative. 0 mauvaise réponse sur la nuit.
- Pourquoi le repli A/B valait la peine : sur un énoncé à plusieurs exemples, l'extracteur peut se
  tromper d'association ; les deux solveurs indépendants ont montré tout de suite que c'était
  l'attendu qui clochait, pas le code (même valeur 290521 par deux méthodes différentes).

| Candidate (processus complet, CPython 3.13) | P1 | P2 |
|---|---|---|
| `best.py` (arêtes + anti-boucle, les deux parties) | 0,14 s les deux parties | (inclus) |
| `solve_a.py` (P1 domaines de formes, P2 z3) | 0,23 s | 4,8 s |
| `solve_b.py` (P1 arêtes, P2 scipy milp) | 0,45 s | 3,7 s (après installation de scipy) |

## Révision critique (passe adversariale)

1. *La partie 1 ne doit PAS utiliser l'anti-boucle.* Elle déduit plus que la règle locale de
   l'énoncé : avec elle, la « partie 1 » donnerait directement 8752893467. best.py sépare les deux.
2. *Coins jamais examinés* (voir plus haut) : bogue réel de la première version de best.py, attrapé
   par le grand exemple. Corrigé par un passage initial sur toutes les cases ; tous les ports le font.
3. *Domaines de formes = arêtes ?* Oui : le domaine d'une case est l'ensemble des paires d'arêtes
   possibles, et la contrainte « exactement 2 » sur des arêtes partagées a la même cohérence d'arcs
   que la règle de comptage. Vérifié : solve_a (domaines) = best.py sur l'input, les exemples et
   40 plans aléatoires.
4. *Anti-boucle correcte ?* Elle n'interdit que les fermetures avant la dernière arête, ce que la
   partie 2 exclut. Les bouts sont mis à jour à chaque arête posée, et journalisés pour le retour
   arrière (ports) ou copiés (best.py).
5. *Une seule boucle à la fin ?* Degré 2 partout ⇒ union de cycles ; aucune fermeture prématurée ⇒
   un seul cycle de NCELL arêtes.
6. *Contre-vérification indépendante* (`tests/check_cross.py`) : 40 plans aléatoires à boucle unique,
   best.py = z3 (solve_a) = scipy milp (solve_b) ; unicité et « 1 nœud » sur l'input et les exemples.
7. *Fuzz* (`tests/fuzz.sh 100`) : 7 ports + awk contre best.py (deux parties) et SQL (partie 1) sur
   100 plans, dont 33 ambigus (plusieurs boucles : la partie 2 dépend alors de l'ordre de recherche,
   que tous reproduisent) : 0 écart.
8. *Entiers.* Réponses ≈ 9e9 : dépasse 32 bits → 64 bits partout (COBOL `PIC S9(18) COMP-5`), et reste
   sous 2⁵³ (JavaScript et awk en doubles restent exacts).
9. *Lignes de longueurs différentes* : complétées par des # (sans effet ici, l'input est carré).

`best.py` = révision : arêtes + anti-boucle, propagation pure (aucune recherche sur l'input),
retour arrière en repli. Les candidates de la nuit restent à côté (solve_b réparé par l'installation
de scipy, code inchangé).
