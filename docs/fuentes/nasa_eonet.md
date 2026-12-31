# NASA EONET: eventos de incendios

## Qué es y para qué la usamos

EONET es la API de NASA que reúne eventos naturales cargados desde otras fuentes. De acá sale la otra mitad de la pregunta del proyecto: cuántos incendios hubo en cada estado de EE. UU. y en cada mes.

Usamos la versión 3 ([documentación oficial](https://eonet.gsfc.nasa.gov/docs/v3)) y la categoría `wildfires`, que tiene incendios desde junio de 2015.

## Acceso y variable en .env

No pide key, así que no tiene variable en `.env`.

Airbyte no tiene un conector oficial para esta fuente: se arma con Connector Builder y se exporta a `airbyte/connectors/`.

## Endpoints y parámetros

Base: `https://eonet.gsfc.nasa.gov/api/v3/`

Endpoints: `/events` (también `/events/geojson`), `/categories`, `/categories/wildfires`, `/sources`, `/layers` y `/magnitudes`.

Los incendios se piden a `/events`:

| Parámetro | Valor |
|---|---|
| `category` | Categoría, por ejemplo `wildfires` |
| `source` | Fuentes separadas por coma, por ejemplo `IRWIN,InciWeb` |
| `status` | `open` (por defecto), `closed` o `all` |
| `start`, `end` | Fechas `YYYY-MM-DD` |
| `days` | Cantidad de días |
| `limit` | Cantidad máxima de eventos |
| `bbox` | Rectángulo, en este orden: longitud mínima, latitud máxima, longitud máxima, latitud mínima |
| `magID`, `magMin`, `magMax` | Filtro por magnitud |

Dos cuidados al pedir por fecha:

- Usar `/events?category=wildfires`. En las pruebas, `/categories/wildfires` ignoró `end`.
- Indicar `status=all`. Si no, la API devuelve solo los eventos abiertos.

## Ejemplo de llamada y respuesta recortada

Probado el 31/12/2026:

```bash
curl "https://eonet.gsfc.nasa.gov/api/v3/events?category=wildfires&status=all&start=2023-07-01&end=2023-07-31&limit=3"
```

```json
{
  "events": [
    {
      "id": "EONET_6576",
      "title": "Bear Creek Wildfire, Hinsdale, Colorado",
      "closed": "2023-11-27T00:00:00Z",
      "categories": [{ "id": "wildfires", "title": "Wildfires" }],
      "sources": [{ "id": "IRWIN", "url": "https://irwin.doi.gov/observer/" }],
      "geometry": [
        {
          "magnitudeValue": 1102.00,
          "magnitudeUnit": "acres",
          "date": "2023-07-30T14:05:00Z",
          "type": "Point",
          "coordinates": [-107.29995, 37.521333]
        }
      ]
    }
  ]
}
```

Es el primero de los tres eventos, sin todos sus campos. Está guardado en [eonet_wildfires_ejemplo.json](ejemplos/eonet_wildfires_ejemplo.json).

## Campos que usamos y columna de staging

| Campo | Qué es | Columna de staging |
|---|---|---|
| `id` | Id del evento | Pendiente de confirmar |
| `title` | Nombre del evento | Pendiente de confirmar |
| `closed` | Fecha de cierre en EONET | Pendiente de confirmar |
| `sources[].id` | Fuente que cargó el evento | Pendiente de confirmar |
| `geometry[].date` | Fecha y hora del registro | Pendiente de confirmar |
| `geometry[].type` | Tipo de geometría, por ejemplo `Point` | Pendiente de confirmar |
| `geometry[].coordinates` | En un punto, longitud y latitud, en ese orden | Pendiente de confirmar |
| `geometry[].magnitudeValue` | Tamaño del incendio, si la fuente lo informa | Pendiente de confirmar |
| `geometry[].magnitudeUnit` | Unidad del tamaño | Pendiente de confirmar |

## Límites, paginación y particularidades

**Pedidos.** La documentación no menciona paginación ni límite de pedidos. Para no traer respuestas muy grandes, se pide mes por mes.

**La cantidad de eventos depende de la fuente.** EONET cambió de fuentes con los años, así que un salto entre dos años puede venir de ahí y no de que haya habido más incendios. Conteo aproximado en EE. UU.:

| Mes | Eventos | Fuentes principales |
|---|---|---|
| Agosto de 2020 | 124 | InciWeb y PDC |
| Agosto de 2023 | 45 | IRWIN e InciWeb |
| Agosto de 2024 | 123 | IRWIN y GDACS |
| Agosto de 2025 | 136 | IRWIN y GDACS |

Se contó el 31/12/2026 con rectángulos que cubren EE. UU., que también pueden incluir puntos de Canadá o México cercanos a la frontera.

**No trae el estado.** Ningún campo lo indica: hay que ubicar cada punto en un mapa de estados. El mapa que se va a usar: Pendiente de confirmar.

**No todo es un incendio forestal.** La categoría `wildfires` incluye quemas prescritas, es decir, fuegos planificados, con «RX Prescribed Fire» en el título. Si se excluyen: Pendiente de confirmar.

**El tamaño no siempre viene.** En los meses revisados, InciWeb deja `magnitudeValue` vacío e IRWIN lo completa. La unidad también cambia: IRWIN usa acres y GDACS, hectáreas.

**La ubicación es aproximada.** EONET aclara que no es una fuente oficial de datos espaciales precisos. La mayoría de las geometrías son puntos, pero también hay polígonos.

**`closed` puede no ser el final real del incendio.** Qué fecha define el mes de cada incendio: Pendiente de confirmar.
