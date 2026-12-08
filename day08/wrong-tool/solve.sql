-- AoC 2026 jour 8 — Word Pass, en SQL pur (sqlite3).
-- Le « mauvais outil » : une base de données pour remonter une chaîne de 100 000 milliards de
-- lettres qu'on ne construit jamais.
-- 1. Les trois lignes (seed, départ, longueur) → table cfg(seed, L0, st, n).
-- 2. Une ligne par lettre demandée : (partie, i, p = départ − 1 + i (+ 1e14 en partie 2)).
-- 3. CTE récursive walk(part, i, p, m) : chaque ligne est un état de la remontée.
--      m NULL         → on estime m = ⌊(√(8q+1) − 1)/2⌋ avec q = p − L0 (sqrt en double) ;
--      m trop grand   → m − 1 ; m trop petit → m + 1 (la correction se fait elle aussi par récursion) ;
--      m exact        → l'étape k = m + 1 a écrit p : p ← 2m − (p − (L0 + m(m+1)/2)), m ← NULL.
--    On s'arrête quand p < L0 : la lettre est substr(seed, p + 1, 1).
-- 4. group_concat(… ORDER BY i) recolle les lettres, une ligne par partie.
-- Entiers SQLite = 64 bits : p ≈ 1e14 et m(m+1) ≈ 2e14 tiennent sans problème.
-- Usage : ./run-sql.sh ../input.txt     → deux lignes (partie 1, partie 2).
CREATE TABLE brut(ligne TEXT);
.import /dev/stdin brut
CREATE TABLE cfg AS
WITH v AS (SELECT row_number() OVER (ORDER BY rowid) AS r,
                  trim(substr(ligne, instr(ligne, ':') + 1)) AS val
           FROM brut WHERE trim(ligne) <> '')
SELECT (SELECT val FROM v WHERE r = 1) AS seed,
       length((SELECT val FROM v WHERE r = 1)) AS L0,
       CAST((SELECT val FROM v WHERE r = 2) AS INTEGER) AS st,
       CAST((SELECT val FROM v WHERE r = 3) AS INTEGER) AS n;

WITH RECURSIVE
idx(i) AS (SELECT 0 UNION ALL SELECT i + 1 FROM idx, cfg WHERE i + 1 < cfg.n),
walk(part, i, p, m) AS (
  SELECT part.k, idx.i, cfg.st - 1 + idx.i + part.k * 100000000000000, NULL
  FROM idx, cfg, (SELECT 0 AS k UNION ALL SELECT 1) AS part
  UNION ALL
  SELECT part, i,
         CASE WHEN m IS NULL
                OR m * (m + 1) / 2 > p - L0
                OR (m + 1) * (m + 2) / 2 <= p - L0 THEN p
              ELSE 2 * m - (p - (L0 + m * (m + 1) / 2)) END,
         CASE WHEN m IS NULL THEN CAST((sqrt(8 * (p - L0) + 1) - 1) / 2 AS INTEGER)
              WHEN m * (m + 1) / 2 > p - L0 THEN m - 1
              WHEN (m + 1) * (m + 2) / 2 <= p - L0 THEN m + 1
              ELSE NULL END
  FROM walk, cfg
  WHERE p >= L0
)
SELECT group_concat(substr(cfg.seed, p + 1, 1), '' ORDER BY i)
FROM walk, cfg
WHERE p < cfg.L0 AND m IS NULL
GROUP BY part ORDER BY part;
