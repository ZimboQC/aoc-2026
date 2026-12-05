-- AoC 2026 jour 5 — Rhythmic Factory, en SQL pur (sqlite3).
-- Le « mauvais outil » : une base de données pour jouer avec un micro-ondes.
-- 1. Une CTE récursive découpe la ligne de boutons « [..] [..] » en une table bouton(t).
-- 2. Un bouton appliqué à une valeur v, c'est une seule expression CASE :
--    ajout = concaténation de texte, [A->B] = replace() sur le texte, [oct] = printf('%o'),
--    puis CAST(... AS INTEGER) (donc « 02 » vaut 2, comme int() en Python).
-- 3. Partie 1 : CTE récursive (v, profondeur) arrêtée à 3 pressions, puis sum(DISTINCT v).
--    Partie 2 : table arete(v, w) des 10 000 valeurs × boutons (w <= 9999 : « le bouton ne fait
--    rien » ne crée pas d'arête utile), puis CTE récursive en UNION (pas UNION ALL) : SQLite
--    écarte les valeurs déjà vues, c'est un parcours en largeur, et il s'arrête tout seul.
-- Usage : ./run-sql.sh ../input.txt
CREATE TABLE brut(ligne TEXT);
.import /dev/stdin brut
CREATE TABLE bouton(t TEXT, genre TEXT, a INTEGER, sa TEXT, sb TEXT);
WITH RECURSIVE sp(t, rest) AS (
  SELECT NULL, (SELECT group_concat(ligne, ' ') FROM brut)
  UNION ALL
  SELECT substr(rest, instr(rest, '[') + 1, instr(rest, ']') - instr(rest, '[') - 1),
         substr(rest, instr(rest, ']') + 1)
  FROM sp WHERE instr(rest, '[') > 0
)
INSERT INTO bouton
  SELECT t,
    CASE WHEN t = 'oct' THEN 'oct' WHEN t = 'bksp' THEN 'bksp'
         WHEN t LIKE '*%' THEN 'mul' WHEN t LIKE '/%' THEN 'div'
         WHEN instr(t, '->') > 0 THEN 'rep' ELSE 'app' END,
    CAST(ltrim(t, '*/') AS INTEGER),
    CASE WHEN instr(t, '->') > 0 THEN substr(t, 1, instr(t, '->') - 1) ELSE t END,
    CASE WHEN instr(t, '->') > 0 THEN substr(t, instr(t, '->') + 2) END
  FROM sp WHERE t IS NOT NULL;
WITH RECURSIVE r(v, d) AS (
  SELECT 0, 0
  UNION
  SELECT CASE genre
           WHEN 'oct'  THEN CAST(printf('%o', v) AS INTEGER)
           WHEN 'bksp' THEN v / 10
           WHEN 'mul'  THEN v * a
           WHEN 'div'  THEN v / a
           WHEN 'rep'  THEN CAST(replace(CAST(v AS TEXT), sa, sb) AS INTEGER)
           ELSE CASE WHEN v = 0 THEN a ELSE CAST(v || sa AS INTEGER) END
         END, d + 1
  FROM r, bouton WHERE d < 3
)
SELECT sum(DISTINCT v) FROM r;
-- Partie 2 : d'abord le graphe des 10 000 valeurs (une arête v → w par bouton, w <= 9999),
-- puis la fermeture depuis 0. (SQLite refuse la table récursive dans une sous-requête :
-- « circular reference: r » ; d'où la table d'arêtes calculée avant.)
CREATE TABLE arete(v INTEGER, w INTEGER);
WITH RECURSIVE n(v) AS (SELECT 0 UNION ALL SELECT v + 1 FROM n WHERE v < 9999)
INSERT INTO arete
  SELECT * FROM (
    SELECT v, CASE genre
                WHEN 'oct'  THEN CAST(printf('%o', v) AS INTEGER)
                WHEN 'bksp' THEN v / 10
                WHEN 'mul'  THEN v * a
                WHEN 'div'  THEN v / a
                WHEN 'rep'  THEN CAST(replace(CAST(v AS TEXT), sa, sb) AS INTEGER)
                ELSE CASE WHEN v = 0 THEN a ELSE CAST(v || sa AS INTEGER) END
              END AS w
    FROM n, bouton
  ) WHERE w <= 9999;
CREATE INDEX arete_v ON arete(v);
WITH RECURSIVE r(v) AS (
  SELECT 0
  UNION
  SELECT arete.w FROM r JOIN arete ON arete.v = r.v
)
SELECT sum(v) FROM r;
