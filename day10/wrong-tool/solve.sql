-- AoC 2026 jour 10 — Icy Expanse, partie 1 en SQL pur (sqlite3).
-- Le « mauvais outil » : une base de données pour guider des robots dans des labyrinthes.
-- 1. Les lignes → (région = nombre de lignes vides avant, ligne r) → table cell des cases non-#.
-- 2. edge : les arêtes entre cases voisines (4 jointures sur un index (reg, r, c)).
-- 3. Garde-fou : chaque compartiment doit être un ARBRE (labyrinthe parfait) : par région,
--    arêtes = cases − robots (un robot par compartiment). Vrai sur l'input et l'exemple.
-- 4. CTE récursive walk : depuis chaque robot, on avance sans jamais revenir sur la case
--    précédente ; dans un arbre, chaque case est atteinte une seule fois, à sa distance exacte
--    (pas besoin de file ni de « déjà vu », que SQL n'a pas). Distances robot → abri.
-- 5. Affectation : CTE récursive sur (robot i, masque d'abris utilisés, coût), en n'essayant que
--    les abris atteignables ; minimum par région, puis produit (CTE récursive, SQLite n'a pas de PRODUCT).
-- Usage : ./run-sql.sh ../input.txt     → une ligne (partie 1), ou ERREUR si un compartiment a un cycle.
.separator "~" "\n"
CREATE TABLE brut(l TEXT);
.import /dev/stdin brut
CREATE TABLE rl AS
  SELECT reg, l, row_number() OVER (PARTITION BY reg ORDER BY n) - 1 AS r
  FROM (SELECT rowid AS n, rtrim(l, char(13)) AS l,
               sum(rtrim(l, char(13)) = '') OVER (ORDER BY rowid) AS reg FROM brut)
  WHERE l <> '';
CREATE TABLE cell AS
  WITH RECURSIVE cc(c) AS (SELECT 0 UNION ALL SELECT c + 1 FROM cc WHERE c + 1 < (SELECT max(length(l)) FROM rl))
  SELECT reg, r, c, substr(l, c + 1, 1) AS ch FROM rl, cc
  WHERE c < length(l) AND substr(l, c + 1, 1) <> '#';
CREATE UNIQUE INDEX icell ON cell(reg, r, c);
CREATE TABLE edge AS
            SELECT a.reg, a.r AS r1, a.c AS c1, b.r AS r2, b.c AS c2 FROM cell a JOIN cell b ON b.reg = a.reg AND b.r = a.r     AND b.c = a.c + 1
  UNION ALL SELECT a.reg, a.r, a.c, b.r, b.c FROM cell a JOIN cell b ON b.reg = a.reg AND b.r = a.r     AND b.c = a.c - 1
  UNION ALL SELECT a.reg, a.r, a.c, b.r, b.c FROM cell a JOIN cell b ON b.reg = a.reg AND b.r = a.r + 1 AND b.c = a.c
  UNION ALL SELECT a.reg, a.r, a.c, b.r, b.c FROM cell a JOIN cell b ON b.reg = a.reg AND b.r = a.r - 1 AND b.c = a.c;
CREATE INDEX iedge ON edge(reg, r1, c1);
CREATE TABLE arbre AS
  SELECT k.reg, (SELECT count(*) FROM edge e WHERE e.reg = k.reg) / 2
                = k.ncell - k.nrob AS ok
  FROM (SELECT reg, count(*) AS ncell, sum(ch = '@') AS nrob FROM cell GROUP BY reg) k;
CREATE TABLE dist AS
  WITH RECURSIVE walk(reg, rob, r, c, pr, pc, d) AS (
    SELECT cell.reg, r * 100000 + c, r, c, -1, -1, 0
    FROM cell JOIN arbre ON arbre.reg = cell.reg AND arbre.ok WHERE ch = '@'
    UNION ALL
    SELECT w.reg, w.rob, e.r2, e.c2, w.r, w.c, w.d + 1
    FROM walk w JOIN edge e ON e.reg = w.reg AND e.r1 = w.r AND e.c1 = w.c
    WHERE NOT (e.r2 = w.pr AND e.c2 = w.pc))
  SELECT w.reg, w.rob, w.r * 100000 + w.c AS sh, w.d
  FROM walk w JOIN cell s ON s.reg = w.reg AND s.r = w.r AND s.c = w.c AND s.ch = 'S';
WITH RECURSIVE
  ro AS (SELECT reg, r * 100000 + c AS rob, row_number() OVER (PARTITION BY reg ORDER BY r, c) - 1 AS i
         FROM cell WHERE ch = '@'),
  sh AS (SELECT reg, r * 100000 + c AS s, row_number() OVER (PARTITION BY reg ORDER BY r, c) - 1 AS j
         FROM cell WHERE ch = 'S'),
  cst AS (SELECT dist.reg, ro.i, sh.j, dist.d FROM dist
          JOIN ro ON ro.reg = dist.reg AND ro.rob = dist.rob
          JOIN sh ON sh.reg = dist.reg AND sh.s = dist.sh),
  nr AS (SELECT reg, count(*) AS n FROM ro GROUP BY reg),
  aff(reg, i, mask, tot) AS (
    SELECT reg, 0, 0, 0 FROM nr
    UNION ALL
    SELECT a.reg, a.i + 1, a.mask | (1 << cst.j), a.tot + cst.d
    FROM aff a JOIN cst ON cst.reg = a.reg AND cst.i = a.i
    WHERE (a.mask >> cst.j) & 1 = 0),
  best AS (SELECT a.reg, min(a.tot) AS m, row_number() OVER (ORDER BY a.reg) AS k
           FROM aff a JOIN nr ON nr.reg = a.reg AND a.i = nr.n GROUP BY a.reg),
  prod(k, v) AS (SELECT 0, 1 UNION ALL SELECT p.k + 1, p.v * b.m FROM prod p JOIN best b ON b.k = p.k + 1)
SELECT CASE WHEN (SELECT min(ok) FROM arbre) = 0 THEN 'ERREUR : compartiment avec cycle'
            WHEN (SELECT count(*) FROM best) < (SELECT count(*) FROM nr) THEN 'ERREUR : affectation impossible'
            ELSE (SELECT v FROM prod ORDER BY k DESC LIMIT 1) END;
