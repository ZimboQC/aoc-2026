-- AoC 2026 jour 7 — Lava Flows, en SQL pur (sqlite3).
-- Le « mauvais outil » : une base de données pour résoudre un système linéaire.
-- 1. Découpage des lignes en instr(n, k, a, b, dx, dy) (k = 'at', 'from', 'between').
-- 2. « at » et « from » sont des différences : arêtes pondérées dans les deux sens (origine = '@').
--    Une CTE récursive (UNION, donc sans doublon ; un cycle cohérent ne crée rien de neuf) atteint
--    tout lieu de la même classe ; racine = le plus petit nom atteint ('@' < 'A' : l'origine gagne).
--    cls(v, r, ox, oy) : pos(v) = pos(r) + (ox, oy).
-- 3. Les « between » (2N − A − B = 0) réécrits sur les racines : matrice creuse m(e, v, c) et
--    seconds membres r(e, x, y), modulo P = 999 999 937.
-- 4. Gauss–Jordan SANS division (row_i ← c_p·row_i − c_i·row_p) : une CTE est interdite dans un
--    trigger, mais un trigger récursif peut faire une étape d'élimination puis se relancer.
--    Une étape = un pivot ; le trigger se rappelle tant qu'il reste une ligne non pivot non vide.
-- 5. Réponse : racine = '@' → décalage ; sinon la ligne pivot de la racine ne doit contenir
--    qu'elle : valeur = second membre · c⁻¹ (puissance P−2 par une CTE récursive), signée.
-- Usage : ./run-sql.sh ../input.txt     → deux lignes « x,y » (ou « ? »).
PRAGMA recursive_triggers = ON;
CREATE TABLE brut(ligne TEXT);
.import /dev/stdin brut
CREATE TABLE prm(p INTEGER); INSERT INTO prm VALUES (999999937);
CREATE TABLE instr AS
WITH s AS (SELECT substr(ligne, 1, instr(ligne, ' is ') - 1) AS n,
                  substr(ligne, instr(ligne, ' is ') + 4) AS rest
           FROM brut WHERE instr(ligne, ' is ') > 0),
t AS (SELECT n, CASE WHEN rest LIKE 'at %' THEN 'at' WHEN rest LIKE 'between %' THEN 'between'
                     ELSE 'from' END AS k, rest FROM s),
u AS (SELECT n, k,
        CASE k WHEN 'at' THEN '@' WHEN 'from' THEN substr(rest, instr(rest, ' from ') + 6)
               ELSE substr(rest, 9, instr(rest, ' and ') - 9) END AS a,
        CASE k WHEN 'between' THEN substr(rest, instr(rest, ' and ') + 5) END AS b,
        CASE k WHEN 'at' THEN substr(rest, 4) WHEN 'from' THEN substr(rest, 1, instr(rest, ' from ') - 1) END AS xy
      FROM t)
SELECT n, k, a, b,
       CAST(substr(xy, 1, instr(xy, ',') - 1) AS INTEGER) AS dx,
       CAST(substr(xy, instr(xy, ',') + 1) AS INTEGER) AS dy
FROM u;
-- arêtes : pos(v) − pos(u) = (dx, dy)
CREATE TABLE arete AS
  SELECT a AS u, n AS v, dx, dy FROM instr WHERE k <> 'between'
  UNION SELECT n, a, -dx, -dy FROM instr WHERE k <> 'between';
CREATE INDEX arete_u ON arete(u);
CREATE TABLE noms AS SELECT n AS v FROM instr UNION SELECT a FROM instr UNION
  SELECT b FROM instr WHERE b IS NOT NULL UNION SELECT '@';
-- atteint(s, t, dx, dy) : pos(t) − pos(s) = (dx, dy)
CREATE TABLE atteint AS
WITH RECURSIVE at_(s, t, dx, dy) AS (
  SELECT v, v, 0, 0 FROM noms
  UNION
  SELECT s, arete.v, at_.dx + arete.dx, at_.dy + arete.dy FROM at_ JOIN arete ON arete.u = at_.t
) SELECT * FROM at_;
-- une contradiction donnerait deux décalages pour la même paire : une ligne de plus en sortie
SELECT 'contradiction' FROM atteint GROUP BY s, t HAVING count(*) > 1 LIMIT 1;
-- min() avec colonnes nues : SQLite prend dx, dy dans la ligne du minimum
CREATE TABLE cls AS SELECT s AS v, min(t) AS r, -dx AS ox, -dy AS oy FROM atteint GROUP BY s;
CREATE UNIQUE INDEX cls_v ON cls(v);
-- équations sur les racines (l'origine vaut 0 : sa colonne disparaît)
CREATE TABLE terme AS
  SELECT i.rowid AS e, c.r AS v, w.coef AS coef, w.coef * c.ox AS kx, w.coef * c.oy AS ky
  FROM instr i
  JOIN (SELECT 1 AS j, 2 AS coef UNION ALL SELECT 2, -1 UNION ALL SELECT 3, -1) w
  JOIN cls c ON c.v = CASE w.j WHEN 1 THEN i.n WHEN 2 THEN i.a ELSE i.b END
  WHERE i.k = 'between';
CREATE TABLE m(e INTEGER, v TEXT, c INTEGER);
CREATE TABLE r(e INTEGER PRIMARY KEY, x INTEGER, y INTEGER);
INSERT INTO m SELECT e, v, ((sum(coef) % p) + p) % p FROM terme, prm WHERE v <> '@'
  GROUP BY e, v HAVING sum(coef) % p <> 0;
INSERT INTO r SELECT e, ((-sum(kx) % p) + p) % p, ((-sum(ky) % p) + p) % p FROM terme, prm GROUP BY e;
CREATE INDEX m_ev ON m(e, v); CREATE INDEX m_v ON m(v);
-- Gauss–Jordan par trigger récursif
CREATE TABLE pivot(k INTEGER PRIMARY KEY, e INTEGER UNIQUE, v TEXT, c INTEGER);
CREATE TABLE cible(e INTEGER PRIMARY KEY, ci INTEGER);
CREATE TABLE w(e INTEGER, v TEXT, c INTEGER);
CREATE TABLE tic(k INTEGER);
CREATE TRIGGER etape AFTER INSERT ON tic
WHEN EXISTS (SELECT 1 FROM m WHERE e NOT IN (SELECT e FROM pivot))
BEGIN
  INSERT INTO pivot SELECT NEW.k, e, v, c FROM m WHERE e NOT IN (SELECT e FROM pivot) ORDER BY e, v LIMIT 1;
  DELETE FROM cible;
  INSERT INTO cible SELECT m.e, m.c FROM m, pivot pv
    WHERE pv.k = NEW.k AND m.v = pv.v AND m.e <> pv.e;
  DELETE FROM w;
  INSERT INTO w SELECT e, v, ((sum(t) % p) + p) % p FROM (
      SELECT m.e AS e, m.v AS v, (pv.c * m.c) % prm.p AS t
        FROM m JOIN cible ON cible.e = m.e, pivot pv, prm WHERE pv.k = NEW.k
      UNION ALL
      SELECT cible.e, mp.v, -((cible.ci * mp.c) % prm.p)
        FROM cible, pivot pv JOIN m mp ON mp.e = pv.e, prm WHERE pv.k = NEW.k
    ), prm GROUP BY e, v HAVING sum(t) % p <> 0;
  UPDATE r SET
    x = ((((SELECT c FROM pivot WHERE k = NEW.k) * x
          - (SELECT ci FROM cible WHERE cible.e = r.e) * (SELECT x FROM r r2 WHERE r2.e = (SELECT e FROM pivot WHERE k = NEW.k)) % (SELECT p FROM prm))
          % (SELECT p FROM prm)) + (SELECT p FROM prm)) % (SELECT p FROM prm),
    y = ((((SELECT c FROM pivot WHERE k = NEW.k) * y
          - (SELECT ci FROM cible WHERE cible.e = r.e) * (SELECT y FROM r r2 WHERE r2.e = (SELECT e FROM pivot WHERE k = NEW.k)) % (SELECT p FROM prm))
          % (SELECT p FROM prm)) + (SELECT p FROM prm)) % (SELECT p FROM prm)
    WHERE e IN (SELECT e FROM cible);
  DELETE FROM m WHERE e IN (SELECT e FROM cible);
  INSERT INTO m SELECT * FROM w;
  INSERT INTO tic VALUES (NEW.k + 1);
END;
INSERT INTO tic VALUES (1);
-- une ligne vide avec un second membre non nul = contradiction
SELECT 'contradiction' FROM r WHERE (x <> 0 OR y <> 0) AND e NOT IN (SELECT e FROM m) LIMIT 1;
-- réponses
WITH RECURSIVE tg(i, name) AS (VALUES (1, 'SHOVEL'), (2, 'X')),
info AS (
  SELECT tg.i, c.r, c.ox, c.oy, pv.e AS pe,
         (SELECT m.c FROM m WHERE m.e = pv.e AND m.v = pv.v) AS pc,  -- coefficient ACTUEL (la ligne a été remultipliée)
         (SELECT count(*) FROM m WHERE m.e = pv.e) AS nterm
  FROM tg LEFT JOIN cls c ON c.v = tg.name LEFT JOIN pivot pv ON pv.v = c.r
),
pw(i, b, ex, acc) AS (
  SELECT i, pc, (SELECT p - 2 FROM prm), 1 FROM info WHERE pc IS NOT NULL
  UNION ALL
  SELECT i, (b * b) % (SELECT p FROM prm), ex / 2,
         CASE WHEN ex % 2 = 1 THEN (acc * b) % (SELECT p FROM prm) ELSE acc END
  FROM pw WHERE ex > 0
),
val AS (
  SELECT info.i, info.r, info.ox, info.oy, info.nterm,
         (r.x * inv.acc) % prm.p AS vx, (r.y * inv.acc) % prm.p AS vy, prm.p
  FROM info LEFT JOIN pw inv ON inv.i = info.i AND inv.ex = 0
       LEFT JOIN r ON r.e = info.pe, prm
)
SELECT CASE
  WHEN r IS NULL THEN '?'
  WHEN r = '@' THEN ox || ',' || oy
  WHEN nterm = 1 AND vx IS NOT NULL THEN
       (CASE WHEN vx > p / 2 THEN vx - p ELSE vx END + ox) || ',' ||
       (CASE WHEN vy > p / 2 THEN vy - p ELSE vy END + oy)
  ELSE '?' END
FROM val ORDER BY i;
