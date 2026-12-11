# Jour 11 — Sprawling Warehouse

- Type : un petit langage d'assemblage à un seul registre (`acc`). Deux instructions : `acc = acc + X` et `acc = X - acc`, chacune pouvant porter une condition `if acc < Y` ou `if acc > Y`.
- Input : 178 instructions, dont 95 conditionnelles ; constantes jusqu'à ~8,7 × 10¹³ en valeur absolue.

## Partie 1
On part de `acc = 2026` et on exécute le programme de haut en bas. La valeur finale est l'identifiant d'emplacement.
Approche : interprétation directe, une passe. Réponse acceptée : **20000939**.
Le premier essai de code a planté avant toute soumission (erreur d'analyse : pour `acc = X - acc`, le membre de gauche est `acc`, pas `X`) ; rien n'a été soumis. Le second essai, corrigé, a été accepté en mode solo.

## Partie 2
Le logiciel fait l'inverse de ce qu'on croyait : on lui donne un identifiant d'emplacement et il renvoie le numéro de l'objet. Les identifiants sont des entiers quelconques, même négatifs. On demande **combien** d'identifiants d'emplacement produisent l'objet 2026.
L'espace des entrées est infini : impossible d'essayer toutes les valeurs.
Approche gagnante : **remonter le programme à l'envers**, en partant de la sortie {2026}. On garde l'ensemble des valeurs encore possibles sous forme d'union d'intervalles fermés triés (bornes infinies permises pendant le calcul).
- `acc = acc + X` : la préimage est l'ensemble décalé de −X.
- `acc = X - acc` : la préimage est l'ensemble réfléchi, v → X − v.
- Avec une condition : on garde la préimage restreinte au domaine où la condition est vraie, plus l'ensemble inchangé restreint au domaine où elle est fausse.
Après chaque étape, on trie et on fusionne les intervalles. À la fin, on additionne les longueurs. Réponse acceptée : **181611556387898** (ensemble final borné, 92 288 intervalles).
Vérifications faites avant la soumission : l'exemple donne 40 et retrouve exactement les 40 identifiants listés dans l'énoncé ; force brute sur l'exemple entre −20 000 et 20 000 : mêmes 40 valeurs ; 300 programmes aléatoires comparés à la force brute : 0 écart.

## Course
- Partie 1 : mode solo, extraction de confiance haute. ★1 à 0 h 00 min 11 s.
- Partie 2 : extraction de confiance **basse** (l'exemple extrait était la liste des 40 identifiants, sans réponse attendue), donc course A/B. Chien de garde `--timeout 20`.
  - A : remontée par intervalles (ci-dessus), fini en 0,44 s.
  - B : prémisse différente prévue (découpage de la droite en morceaux délimités par les seuils), mais le code écrit était faux et a planté (AssertionError) en 0,38 s.
  - A était donc le seul solveur valide ; sa réponse a été soumise et acceptée. ★2 à 0 h 03 min 32 s.
  - Le chien de garde n'a pas eu à intervenir (0,44 s).
- Le temps entre ★1 et ★2 (environ 3 min 20 s) vient surtout de l'écriture et de la vérification hors ligne du solveur de remontée (prototype, force brute, fuzz) avant de lancer la course.

## Phase B
- `solve_b.py` réécrit après la course : partie 1 par expression régulière ; partie 2 par la même remontée, mais l'ensemble est codé par ses **bords** (événements +1/−1), avec des transformations d'événements. Il redonne les deux réponses acceptées et 40 sur l'exemple.
- Piste écartée : propager la fonction complète vers l'avant sous forme de morceaux affines. Le nombre de morceaux explose (3,7 millions dès l'instruction 90, puis dépassement mémoire), même en fusionnant les morceaux voisins de même pente et même décalage.
- `best.py` : la remontée par intervalles, avec les deux parties.
