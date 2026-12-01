# Jour 1 — Dusty Shed
- Type : comptage de fréquences (histogramme). Input : 2008 lignes, 500 IDs distincts (101–999).
- Algos candidats : Counter (hash), tri + runs, tableau indexé par ID.
- Pièges : égalités au 3e rang (vérifié : P1 comptes 7,6,6 puis 5 ; P2 comptes 1,1,2 puis 3 → aucune ambiguïté), lignes vides en fin de fichier (split()).
