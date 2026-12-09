-- AoC 2026 jour 9 — Peaceful Parlor, partie 1 en SQL pur (sqlite3).
-- Le « mauvais outil » : une base de données pour déduire des traces de circuit.
-- 1. Le plan → table cell(p, r, c, ch) (grille complétée par des # à droite).
-- 2. L'état de TOUTES les arêtes tient dans UN blob : l'octet e+1 décrit l'arête e
--    (2p = p–(p+1), 2p+1 = p–(p+C)) : '?' inconnue, '0' coupée, '1' posée ; un octet sentinelle
--    '0' à la fin sert d'arête « hors grille ».
-- 3. CTE récursive sweep(k, st, prev) : chaque ligne est UN balayage complet (style Jacobi) de la
--    règle « exactement 2 sur 4 » : une arête inconnue devient '0' si l'une de ses deux cases a déjà
--    2 arêtes posées, '1' si l'une de ses cases n'a plus que 2 arêtes possibles. Le nouvel état se
--    calcule par une sous-requête corrélée (group_concat ordonné sur les 2N arêtes). On s'arrête au
--    point fixe (st = prev) : 23 balayages sur l'input.
-- 4. Somme de coût(forme) × (1 + ligne + 1000 × colonne) sur les cases à 2 arêtes posées.
-- Usage : ./run-sql.sh ../input.txt     → une ligne (partie 1).
.separator "~" "\n"
CREATE TABLE brut(ligne TEXT);
.import /dev/stdin brut
CREATE TABLE lg AS
  SELECT row_number() OVER (ORDER BY rowid) - 1 AS r, rtrim(ligne, char(13)) AS l
  FROM brut WHERE trim(ligne) <> '';
CREATE TABLE dim AS SELECT count(*) AS NR, max(length(l)) AS NC, 2 * count(*) * max(length(l)) + 1 AS S FROM lg;
CREATE TABLE cell AS
  WITH RECURSIVE cc(c) AS (SELECT 0 UNION ALL SELECT c + 1 FROM cc, dim WHERE c + 1 < dim.NC)
  SELECT lg.r * dim.NC + cc.c AS p, lg.r AS r, cc.c AS c,
         CASE WHEN cc.c < length(lg.l) THEN substr(lg.l, cc.c + 1, 1) ELSE '#' END AS ch
  FROM lg, cc, dim;
-- positions (1-based) des 4 arêtes de chaque case dans le blob ; S = sentinelle hors grille
CREATE TABLE cinc AS
  SELECT p, ch,
         CASE WHEN r > 0         THEN 2 * (p - NC) + 2 ELSE S END AS u,
         CASE WHEN c < NC - 1     THEN 2 * p + 1       ELSE S END AS rt,
         CASE WHEN r < NR - 1     THEN 2 * p + 2       ELSE S END AS d,
         CASE WHEN c > 0         THEN 2 * (p - 1) + 1 ELSE S END AS lf
  FROM cell, dim;
-- masques des formes (haut=1 droite=2 bas=4 gauche=8) et coûts
CREATE TABLE forme(ch TEXT, m INT, cout INT);
INSERT INTO forme VALUES ('|',5,2),('-',10,3),('F',6,5),('7',12,7),('L',3,11),('J',9,13);
-- toutes les arêtes e = 0 … 2N−1, avec leurs deux cases (b peut être hors grille : arête invalide)
CREATE TABLE ed AS
  WITH RECURSIVE n(e) AS (SELECT 0 UNION ALL SELECT e + 1 FROM n, dim WHERE e + 1 < dim.S - 1)
  SELECT n.e AS e,
         a.ch AS cha, a.u AS au, a.rt AS ar, a.d AS ad, a.lf AS al,
         b.ch AS chb, b.u AS bu, b.rt AS br, b.d AS bd, b.lf AS bl,
         CASE WHEN n.e % 2 = 0 THEN (a.rt <> dim.S) ELSE (a.d <> dim.S) END AS valide,
         n.e % 2 AS bas
  FROM n, dim
  JOIN cinc a ON a.p = n.e / 2
  LEFT JOIN cinc b ON b.p = CASE WHEN n.e % 2 = 0 THEN n.e / 2 + 1 ELSE n.e / 2 + dim.NC END;
-- état initial : # et bords coupent ; une trace intacte fixe ses arêtes
CREATE TABLE init AS
  SELECT CAST(group_concat(
           CASE WHEN NOT valide OR cha = '#' OR chb = '#' THEN '0'
                WHEN fa.m IS NOT NULL THEN CASE WHEN fa.m & (CASE WHEN bas THEN 4 ELSE 2 END) THEN '1' ELSE '0' END
                WHEN fb.m IS NOT NULL THEN CASE WHEN fb.m & (CASE WHEN bas THEN 1 ELSE 8 END) THEN '1' ELSE '0' END
                ELSE '?' END, '' ORDER BY e) || '0' AS BLOB) AS st
  FROM ed LEFT JOIN forme fa ON fa.ch = ed.cha LEFT JOIN forme fb ON fb.ch = ed.chb;

WITH RECURSIVE sweep(k, st, prev) AS (
  SELECT 0, st, NULL FROM init
  UNION ALL
  SELECT k + 1,
         (SELECT CAST(group_concat(
            CASE WHEN substr(sweep.st, e + 1, 1) <> x'3F' THEN CAST(substr(sweep.st, e + 1, 1) AS TEXT)
                 WHEN ona = 2 OR onb = 2 THEN '0'
                 WHEN ona + una = 2 OR onb + unb = 2 THEN '1'
                 ELSE '?' END, '' ORDER BY e) || '0' AS BLOB)
          FROM (SELECT e,
                  (substr(sweep.st, au, 1) = x'31') + (substr(sweep.st, ar, 1) = x'31')
                + (substr(sweep.st, ad, 1) = x'31') + (substr(sweep.st, al, 1) = x'31') AS ona,
                  (substr(sweep.st, au, 1) = x'3F') + (substr(sweep.st, ar, 1) = x'3F')
                + (substr(sweep.st, ad, 1) = x'3F') + (substr(sweep.st, al, 1) = x'3F') AS una,
                  (substr(sweep.st, bu, 1) = x'31') + (substr(sweep.st, br, 1) = x'31')
                + (substr(sweep.st, bd, 1) = x'31') + (substr(sweep.st, bl, 1) = x'31') AS onb,
                  (substr(sweep.st, bu, 1) = x'3F') + (substr(sweep.st, br, 1) = x'3F')
                + (substr(sweep.st, bd, 1) = x'3F') + (substr(sweep.st, bl, 1) = x'3F') AS unb
                FROM ed)),
         st
  FROM sweep WHERE prev IS NULL OR st <> prev
),
fin AS (SELECT st FROM sweep ORDER BY k DESC LIMIT 1),
masques AS (
  SELECT p, (substr(fin.st, u, 1) = x'31') * 1 + (substr(fin.st, rt, 1) = x'31') * 2
          + (substr(fin.st, d, 1) = x'31') * 4 + (substr(fin.st, lf, 1) = x'31') * 8 AS m
  FROM cinc, fin WHERE ch <> '#'
)
SELECT sum(forme.cout * (1 + p / dim.NC + 1000 * (p % dim.NC)))
FROM masques JOIN forme ON forme.m = masques.m, dim;
