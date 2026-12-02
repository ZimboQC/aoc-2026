-- AoC 2026 jour 2 — Fulminating Farmland, en SQL pur (sqlite3).
-- Le « mauvais outil » : une base de données pour piloter un robot.
-- Deux CTE récursives : une qui marche lettre par lettre (partie 1),
-- une qui rejoue le glouton pas à pas avec les compteurs dans un tableau JSON (partie 2).
-- Usage : ./run-sql.sh ../input.txt
CREATE TABLE brut(ligne TEXT);
.import /dev/stdin brut
CREATE TABLE prog AS SELECT group_concat(trim(ligne), '') AS s FROM brut;
CREATE TABLE dd(d INTEGER);
INSERT INTO dd VALUES (1),(2),(3),(4),(5),(6);

-- Partie 1 : (i, pos, tot) ; couleur t = position de la lettre dans 'roygbv' (0..5).
WITH RECURSIVE marche(i, pos, tot) AS (
  SELECT 0, 0, 0
  UNION ALL
  SELECT i + 1,
         instr('roygbv', substr(s, i + 1, 1)) - 1,
         tot + ((instr('roygbv', substr(s, i + 1, 1)) - 1 - pos + 5) % 6) + 1
  FROM marche, prog
  WHERE i < length(s)
)
SELECT tot FROM marche ORDER BY i DESC LIMIT 1;

-- Partie 2 : (pas, pos, compteurs JSON, tot) ; à chaque pas, le plus grand d dont la couleur reste.
WITH RECURSIVE
  comptes(cs) AS (
    SELECT json_array(
      length(s) - length(replace(s, 'r', '')), length(s) - length(replace(s, 'o', '')),
      length(s) - length(replace(s, 'y', '')), length(s) - length(replace(s, 'g', '')),
      length(s) - length(replace(s, 'b', '')), length(s) - length(replace(s, 'v', '')))
    FROM prog),
  glouton(pas, pos, cs, tot) AS (
    SELECT 0, 0, cs, 0 FROM comptes
    UNION ALL
    SELECT g.pas + 1,
           (g.pos + dd.d) % 6,
           json_set(g.cs, '$[' || ((g.pos + dd.d) % 6) || ']',
                    json_extract(g.cs, '$[' || ((g.pos + dd.d) % 6) || ']') - 1),
           g.tot + dd.d
    FROM glouton g
    JOIN dd ON dd.d = (SELECT d2.d FROM dd d2
                       WHERE json_extract(g.cs, '$[' || ((g.pos + d2.d) % 6) || ']') > 0
                       ORDER BY d2.d DESC LIMIT 1)
  )
SELECT tot FROM glouton ORDER BY pas DESC LIMIT 1;
