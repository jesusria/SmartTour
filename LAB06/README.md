# Lab 06 · Visualización del Data Warehouse SmartTour con Metabase

Metabase (`smarttour-metabase`, http://localhost:3000) conectado al Data Warehouse de la Lab 05 (`smarttour_db`).

## 06a · Instalación
- Servicio `metabase` añadido al `docker-compose.yml` (imagen fija `metabase/metabase:v0.64.1`, puerto 3000, volumen `metabase_data`).
- Sin bloque `networks`: todos los servicios están en la red por defecto del proyecto, así que Metabase llega a PostgreSQL con el host **`postgres`** (nombre del servicio), no `localhost`.
- Dos volúmenes separados: `postgres_data` (el DW) y `metabase_data` (usuarios, preguntas y dashboards de Metabase, en H2).
- Usuario de solo lectura `bi_smarttour`: `sql/01_usuario_metabase.sql` (principio de mínimo privilegio).

```powershell
docker compose up -d metabase
docker compose ps
docker compose logs -f metabase
```

Conexión en Metabase: PostgreSQL · host `postgres` · puerto 5432 · base de datos `smarttour_db` · usuario `bi_smarttour`.

## 06b · Dashboard turístico SmartTour
- Una pregunta por vista de `LAB05c/sql/08_vistas.sql`.
- `sql/02_consultas_06b.sql`: actividad por municipio con el KPI **visitas a monumentos por cada 100 turistas alojados** y la tarjeta con el KPI global (2.758,63).
- Las tablas de hechos se agregan por separado (CTE) antes de unirlas por municipio, para no multiplicar filas.

## 06c · Siete tipos de gráfico
`sql/03_consultas_06c.sql`, adaptado a nuestro modelo:

| Gráfico | Pregunta | Cambio respecto al enunciado |
|---|---|---|
| 1 Barras | Reservas por categoría | Se usa `estrellas` (numérica) en vez de `categoria`, que viene escrita de varias formas |
| 2 Líneas | Evolución mensual de turistas | No hay fecha de reserva: se usa `fecha_entrada_key` |
| 3 Histograma | Duración de las estancias | Estancias de 1 a 7 noches: una barra por número de noches |
| 4 Dispersión | Turistas vs. visitas a monumentos | Se excluye el municipio 0 «DESCONOCIDO» |
| 5 Circular | Turistas por provincia (%) | — |
| 6 Tabla | Top 20 municipios | — |
| 7 Mapa | Turistas por municipio | — |
| Extra · Mapa | Visitas por oficina de turismo | `dim_oficina_turismo` no tiene `municipio_key` (modelo en estrella): el municipio sale de la tabla de hechos |

Todas las consultas están probadas con el usuario `bi_smarttour` sobre una copia de la base de datos.
