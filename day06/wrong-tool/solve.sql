-- AoC 2026 jour 6 — Obscured Airfield, en SQL pur (sqlite3).
-- Le « mauvais outil » : une base de données pour démêler une grille de lumières.
-- 1. Une CTE récursive découpe chaque ligne « a-b,c,d » en arêtes ; table e(u, v) dans les deux sens.
-- 2. « Tout droit » sans coordonnées : dans une grille, en venant de prev vers cur, le voisin v de
--    cur qui continue en ligne droite est celui qui n'a qu'UN voisin commun avec prev (cur) ;
--    un voisin de côté en a deux (cur et la case en diagonale). Table droit(prev, cur, nxt).
-- 3. Rangée 0 : CTE récursive qui avance tout droit depuis le plus petit coin (degré 2) par son
--    plus petit voisin. Puis une CTE récursive descend TOUTES les colonnes à la fois, tout droit
--    depuis chaque case de la rangée 0. Résultat : grille(r, j, id), O(n) lignes.
-- 4. Partie 1 : la case (k/2, k/2). Partie 2 : les 8 matrices en VALUES, jointes aux positions de
--    1, 2, 3 et de la lumière cherchée ; la translation est fixée par 1, contrôlée par 2 et 3.
-- La table mode(ex) est créée par run-sql.sh (1 = paramètres de l'exemple de l'énoncé).
-- Usage : ./run-sql.sh ../input.txt [ex]
CREATE TABLE brut(ligne TEXT);
.import /dev/stdin brut
CREATE TABLE e(u INTEGER, v INTEGER);
WITH RECURSIVE sp(a, tok, rest) AS (
  SELECT CAST(substr(ligne, 1, instr(ligne, '-') - 1) AS INTEGER), NULL,
         substr(ligne, instr(ligne, '-') + 1) || ','
  FROM brut WHERE instr(ligne, '-') > 0
  UNION ALL
  SELECT a, CAST(substr(rest, 1, instr(rest, ',') - 1) AS INTEGER), substr(rest, instr(rest, ',') + 1)
  FROM sp WHERE rest <> ''
)
INSERT INTO e SELECT a, tok FROM sp WHERE tok IS NOT NULL
        UNION SELECT tok, a FROM sp WHERE tok IS NOT NULL;
CREATE INDEX e_u ON e(u, v);
CREATE TABLE deg AS SELECT u, count(*) AS d FROM e GROUP BY u;
-- nombre de chemins de longueur 2 entre x et y (x ≠ y)
CREATE TABLE deux AS
  SELECT a.u AS x, b.v AS y, count(*) AS c FROM e a JOIN e b ON b.u = a.v
  WHERE b.v <> a.u GROUP BY a.u, b.v;
CREATE UNIQUE INDEX deux_xy ON deux(x, y);
CREATE TABLE droit AS
  SELECT a.u AS prev, a.v AS cur, b.v AS nxt
  FROM e a JOIN e b ON b.u = a.v JOIN deux ON deux.x = a.u AND deux.y = b.v
  WHERE b.v <> a.u AND deux.c = 1;
CREATE INDEX droit_pc ON droit(prev, cur);
CREATE TABLE coin AS
  SELECT u AS c0,
         (SELECT min(v) FROM e WHERE e.u = deg.u) AS a,
         (SELECT max(v) FROM e WHERE e.u = deg.u) AS b
  FROM deg WHERE d = 2 ORDER BY u LIMIT 1;
-- rangée 0
CREATE TABLE r0 AS
WITH RECURSIVE w(j, prev, cur) AS (
  SELECT 1, c0, a FROM coin
  UNION ALL
  SELECT w.j + 1, w.cur, droit.nxt FROM w JOIN droit ON droit.prev = w.prev AND droit.cur = w.cur
)
SELECT 0 AS j, c0 AS id FROM coin UNION ALL SELECT j, cur FROM w;
-- toutes les colonnes à la fois : on descend tout droit depuis chaque case de la rangée 0
CREATE TABLE grille AS
WITH RECURSIVE bas(j, top, down) AS (
  SELECT r0.j, r0.id, e.v FROM r0 JOIN e ON e.u = r0.id WHERE e.v NOT IN (SELECT id FROM r0)
), col(r, j, prev, cur) AS (
  SELECT 1, j, top, down FROM bas
  UNION ALL
  SELECT col.r + 1, col.j, col.cur, droit.nxt FROM col JOIN droit ON droit.prev = col.prev AND droit.cur = col.cur
)
SELECT 0 AS r, j, id FROM r0 UNION ALL SELECT r, j, cur FROM col;
-- partie 1
SELECT id FROM grille WHERE r = (SELECT count(*) FROM r0) / 2 AND j = (SELECT count(*) FROM r0) / 2;
-- partie 2
WITH m(a, b, c, d) AS (VALUES (1,0,0,1), (0,-1,1,0), (-1,0,0,-1), (0,1,-1,0),
                              (1,0,0,-1), (-1,0,0,1), (0,1,1,0), (0,-1,-1,0)),
cible(i, x, y) AS (
  SELECT column1, column2, column3 FROM (VALUES (1,47,30), (2,29,59), (3,56,35)) WHERE (SELECT ex FROM mode) = 0
  UNION ALL
  SELECT column1, column2, column3 FROM (VALUES (1,11,20), (2,10,22), (3,12,20)) WHERE (SELECT ex FROM mode) = 1
),
pos AS (SELECT id, j AS x, r AS y FROM grille),
t AS (
  SELECT m.*, c1.x - (a * p1.x + b * p1.y) AS tx, c1.y - (c * p1.x + d * p1.y) AS ty
  FROM m, pos p1, cible c1 WHERE p1.id = 1 AND c1.i = 1
)
SELECT DISTINCT (a * q.x + b * q.y + tx) || ',' || (c * q.x + d * q.y + ty)
FROM t, pos p2, cible c2, pos p3, cible c3, pos q
WHERE p2.id = 2 AND c2.i = 2 AND p3.id = 3 AND c3.i = 3
  AND a * p2.x + b * p2.y + tx = c2.x AND c * p2.x + d * p2.y + ty = c2.y
  AND a * p3.x + b * p3.y + tx = c3.x AND c * p3.x + d * p3.y + ty = c3.y
  AND q.id = CASE (SELECT ex FROM mode) WHEN 1 THEN 7 ELSE 2026 END;
