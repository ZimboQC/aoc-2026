-- AoC 2026 jour 4 — Perilous Pier, en SQL pur (sqlite3).
-- Le « mauvais outil » : une base de données pour trouver la période d'un code-barres.
-- 1. Chaque ligne de la liste devient une rangée de la table brut.
-- 2. Une CTE récursive découpe chaque ligne caractère par caractère ; on garde les couleurs
--    connues dans connu(l, i, g, ch) : ligne, position dans la ligne, position globale
--    (lignes recollées : décalage = somme fenêtrée des longueurs précédentes), couleur.
-- 3. La période p échoue ssi deux couleurs connues DIFFÉRENTES sont à k·p de distance
--    (k = 1, 2, …) : une auto-jointure a ⋈ nombre k ⋈ b, où b est cherché par sa clé
--    (b.g = a.g + k·p). On prend le plus petit p sans telle paire (NOT EXISTS, p croissant).
--    Partie 1 : à l'intérieur de chaque ligne (clé (l, i)) ; partie 2 : code-barres recollé (clé g).
--    (SQLite refuse une colonne extérieure dans un GROUP BY corrélé, d'où la jointure.)
-- Usage : ./run-sql.sh ../input.txt
CREATE TABLE brut(ligne TEXT);
.import /dev/stdin brut
CREATE TABLE rangee(l INTEGER PRIMARY KEY, s TEXT, n INTEGER, deb INTEGER);
INSERT INTO rangee
  SELECT l, s, length(s), sum(length(s)) OVER (ORDER BY l) - length(s)
  FROM (SELECT row_number() OVER (ORDER BY rowid) AS l, trim(ligne) AS s FROM brut WHERE trim(ligne) <> '');
CREATE TABLE connu(g INTEGER PRIMARY KEY, l INTEGER, i INTEGER, ch TEXT);
WITH RECURSIVE car(l, i, s) AS (
  SELECT l, 0, s FROM rangee
  UNION ALL
  SELECT l, i + 1, s FROM car WHERE i + 1 < length(s)
)
INSERT INTO connu
  SELECT deb + i, car.l, i, substr(car.s, i + 1, 1) FROM car JOIN rangee USING (l)
  WHERE substr(car.s, i + 1, 1) <> '?';
CREATE UNIQUE INDEX connu_li ON connu(l, i);
CREATE TABLE nombre(p INTEGER PRIMARY KEY);
WITH RECURSIVE x(p) AS (SELECT 1 UNION ALL SELECT p + 1 FROM x WHERE p < (SELECT sum(n) FROM rangee))
INSERT INTO nombre SELECT p FROM x;

SELECT
  (SELECT sum((SELECT min(p) FROM nombre
               WHERE p <= r.n AND NOT EXISTS (
                 SELECT 1 FROM connu a
                 JOIN nombre k ON k.p <= (r.n - 1 - a.i) / nombre.p
                 JOIN connu b ON b.l = a.l AND b.i = a.i + k.p * nombre.p
                 WHERE a.l = r.l AND a.ch <> b.ch)))
   FROM rangee r),
  (SELECT p FROM nombre
   WHERE NOT EXISTS (
     SELECT 1 FROM connu a
     JOIN nombre k ON k.p <= ((SELECT count(*) FROM nombre) - 1 - a.g) / nombre.p
     JOIN connu b ON b.g = a.g + k.p * nombre.p
     WHERE a.ch <> b.ch)
   ORDER BY p LIMIT 1);
