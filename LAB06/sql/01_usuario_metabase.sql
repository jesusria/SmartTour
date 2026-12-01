-- Lab 06a · Usuario de solo lectura para Metabase
-- Ejecutar en la Query Tool de smarttour_db (pgAdmin) con el usuario smarttour.

CREATE USER bi_smarttour WITH LOGIN PASSWORD 'bi_smarttour123';

GRANT CONNECT ON DATABASE smarttour_db TO bi_smarttour;
GRANT USAGE ON SCHEMA public TO bi_smarttour;

-- Tablas, vistas y vista materializada que ya existen
GRANT SELECT ON ALL TABLES IN SCHEMA public TO bi_smarttour;

-- Las tablas y vistas que cree smarttour en el futuro también serán legibles
ALTER DEFAULT PRIVILEGES FOR ROLE smarttour IN SCHEMA public
    GRANT SELECT ON TABLES TO bi_smarttour;

-- Comprobación: debe listar las 9 tablas y las vistas
-- SELECT table_name FROM information_schema.role_table_grants
-- WHERE grantee = 'bi_smarttour' ORDER BY table_name;
