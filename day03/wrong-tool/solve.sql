-- AoC 2026 jour 3 — Foggy Forest, en SQL pur (sqlite3).
-- Le « mauvais outil » : une base de données pour chercher des carrés dans une forêt.
-- 1. Chaque ligne de la carte devient une rangée de la table brut (rowid = numéro de rangée).
-- 2. Une CTE récursive découpe chaque rangée caractère par caractère : table arbre(r, c).
-- 3. Une auto-jointure à quatre : p et q donnent l'arête canonique v = (a, b), a > 0, b >= 0 ;
--    les deux autres coins q + (-b, a) et p + (-b, a) sont cherchés par la clé primaire.
--    Partie 1 = carrés avec b = 0 ; partie 2 = tous.
-- Usage : ./run-sql.sh ../input.txt
CREATE TABLE brut(ligne TEXT);
.import /dev/stdin brut
CREATE TABLE arbre(r INTEGER, c INTEGER, PRIMARY KEY (r, c)) WITHOUT ROWID;

WITH RECURSIVE rangee(r, s) AS (
  SELECT row_number() OVER (ORDER BY rowid) - 1, trim(ligne) FROM brut WHERE trim(ligne) <> ''
),
car(r, c, s) AS (
  SELECT r, instr(s, '#') - 1, substr(s, instr(s, '#') + 1) FROM rangee WHERE instr(s, '#') > 0
  UNION ALL
  SELECT r, c + instr(s, '#'), substr(s, instr(s, '#') + 1) FROM car WHERE instr(s, '#') > 0
)
INSERT INTO arbre SELECT r, c FROM car;

SELECT count(*) FILTER (WHERE q.c = p.c), count(*)
FROM arbre p
JOIN arbre q ON q.r > p.r AND q.c >= p.c
JOIN arbre s ON s.r = q.r - (q.c - p.c) AND s.c = q.c + (q.r - p.r)
JOIN arbre t ON t.r = p.r - (q.c - p.c) AND t.c = p.c + (q.r - p.r);
