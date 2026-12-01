-- AoC 2026 jour 1 — Dusty Shed, en SQL pur (sqlite3).
-- Le « mauvais outil » : une base de données pour compter des caisses.
-- Usage : ./run-sql.sh ../input.txt
CREATE TABLE caisses(id INTEGER);
.import --csv /dev/stdin caisses
DELETE FROM caisses WHERE trim(id) = '';

WITH comptes AS (SELECT CAST(id AS INTEGER) AS id, count(*) AS n FROM caisses GROUP BY 1),
     top3    AS (SELECT id FROM comptes ORDER BY n DESC LIMIT 3),
     bas3    AS (SELECT id FROM comptes ORDER BY n ASC  LIMIT 3)
-- SQLite n'a pas de PRODUCT() : on multiplie les 3 lignes à la main avec OFFSET.
SELECT (SELECT id FROM top3 LIMIT 1 OFFSET 0) * (SELECT id FROM top3 LIMIT 1 OFFSET 1) * (SELECT id FROM top3 LIMIT 1 OFFSET 2)
UNION ALL
SELECT (SELECT id FROM bas3 LIMIT 1 OFFSET 0) * (SELECT id FROM bas3 LIMIT 1 OFFSET 1) * (SELECT id FROM bas3 LIMIT 1 OFFSET 2);
