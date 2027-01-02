# NOAA: datos de clima

## Qué es y para qué la usamos

NOAA NCEI publica los registros de estaciones meteorológicas. De acá sale una mitad de la pregunta del proyecto: cuántos días de calor extremo hubo en cada estado de EE. UU. y en cada mes.

La variable clave es `DX90`: los días del mes con una temperatura máxima de 32,2 °C (90 °F) o más. Ya viene calculada por estación en GSOM, el resumen mensual de NOAA.

Hay dos APIs para pedir estos datos:

| | Opción A: CDO API v2 | Opción B: Access Data Service |
|---|---|---|
| Token | Sí, gratis | No |
| Resumen mensual | `GSOM` | `global-summary-of-the-month` |
| Filtro por estado | Sí, con `locationid=FIPS:<código>` | No: las estaciones se piden por id |
| Paginación | `limit` y `offset` | Pendiente de confirmar |
| Límite de pedidos | 5 por segundo y 10.000 por día | Pendiente de confirmar |
| Pruebas | Probada el 01/01/2027 | Probada con datos diarios y mensuales |
| Documentación | [CDO Web Services v2](https://www.ncei.noaa.gov/cdo-web/webservices/v2) | [Access Data Service](https://www.ncei.noaa.gov/support/access-data-service-api-user-documentation) |

**Decisión (01/01/2027):** usamos la opción A, CDO API v2. Probada con token; filtra por estado.

## Acceso y variable en .env

**Opción A.** El token se pide gratis en [ncei.noaa.gov/cdo-web/token](https://www.ncei.noaa.gov/cdo-web/token), que solo solicita un mail. Se guarda en `.env` como `NOAA_CDO_TOKEN` y viaja en el header `token` de cada pedido.

**Opción B.** No usa token ni variable.

Airbyte no tiene un conector oficial para esta fuente, así que se arma con Connector Builder y se exporta a `airbyte/connectors/`. El token nunca va dentro del manifiesto.

## Endpoints y parámetros

### Opción A: CDO API v2

Base: `https://www.ncei.noaa.gov/cdo-web/api/v2/{endpoint}`

Endpoints: `/datasets`, `/datacategories`, `/datatypes`, `/locationcategories`, `/locations`, `/stations` y `/data`.

Los datos salen de `/data`:

| Parámetro | Obligatorio | Valor |
|---|---|---|
| `datasetid` | Sí | Dataset, por ejemplo `GSOM` |
| `startdate`, `enddate` | Sí | Fechas `yyyy-mm-dd` |
| `datatypeid` | No | Variable, por ejemplo `DX90` |
| `locationid` | No | Lugar. Para un estado, `FIPS:<código>` |
| `stationid` | No | Estación |
| `units` | No | `metric` o `standard` |
| `includemetadata` | No | Acepta `false` |
| `limit`, `offset` | No | Paginación |

La lista de estados se obtiene con `/locations?locationcategoryid=ST&limit=52`. Probada el 01/01/2027, devuelve 51 estados; California es `FIPS:06`, Arizona `FIPS:04` y Oregón `FIPS:41`.

### Opción B: Access Data Service

Base: `https://www.ncei.noaa.gov/access/services/data/v1`

| Parámetro | Valor |
|---|---|
| `dataset` | `daily-summaries` o `global-summary-of-the-month` |
| `stations` | Id de la estación, por ejemplo `USW00023174` |
| `startDate`, `endDate` | Fechas `yyyy-mm-dd` |
| `dataTypes` | Variables separadas por coma |
| `units` | Unidades, por ejemplo `metric` |
| `format` | `csv`, `json`, `pdf` o `netcdf` |
| `includeStationName` | `true` agrega el nombre de la estación |
| `includeStationLocation` | Ubicación de la estación. Valores: Pendiente de confirmar |

## Ejemplo de llamada y respuesta recortada

### Opción A

Probado el 01/01/2027:

```bash
curl -H "token: $NOAA_CDO_TOKEN" \
  "https://www.ncei.noaa.gov/cdo-web/api/v2/data?datasetid=GSOM&datatypeid=DX90&locationid=FIPS:06&startdate=2020-01-01&enddate=2020-12-31&units=metric&limit=5"
```

```json
{
  "metadata": {
    "resultset": { "offset": 1, "count": 6605, "limit": 5 }
  },
  "results": [
    {
      "date": "2020-01-01T00:00:00",
      "datatype": "DX90",
      "station": "GHCND:USC00040136",
      "attributes": ",7",
      "value": 0
    }
  ]
}
```

Es el primero de los cinco resultados. La respuesta completa está en [noaa_cdo_gsom_ejemplo.json](ejemplos/noaa_cdo_gsom_ejemplo.json).

### Opción B

Datos diarios, probado el 31/12/2026:

```bash
curl "https://www.ncei.noaa.gov/access/services/data/v1?dataset=daily-summaries&stations=USW00023174&startDate=2020-07-01&endDate=2020-07-03&dataTypes=TMAX,TMIN&format=json&units=metric&includeStationName=true"
```

```json
[
  {
    "DATE": "2020-07-01",
    "STATION": "USW00023174",
    "TMAX": "21.7",
    "TMIN": "17.2",
    "NAME": "LOS ANGELES INTERNATIONAL AIRPORT, CA US"
  }
]
```

La respuesta tiene una fila por día. Los tres días están en [noaa_ads_daily_ejemplo.json](ejemplos/noaa_ads_daily_ejemplo.json).

Datos mensuales, probado el 31/12/2026:

```bash
curl "https://www.ncei.noaa.gov/access/services/data/v1?dataset=global-summary-of-the-month&stations=USW00023174&startDate=2020-01-01&endDate=2020-03-31&dataTypes=DX90,TMAX&format=json&units=metric"
```

```json
[
  {
    "DATE": "2020-01",
    "STATION": "USW00023174",
    "TMAX": "19.9",
    "DX90": "0"
  }
]
```

## Campos que usamos y columna de staging

### Opción A

Campos de cada elemento de `results`, con el tipo que llega en la respuesta:

| Campo | Tipo | Qué es | Columna de staging |
|---|---|---|---|
| `date` | Texto | Mes, como `2020-01-01T00:00:00` (primer día del mes) | Pendiente de confirmar |
| `datatype` | Texto | Variable, como `DX90` | Pendiente de confirmar |
| `station` | Texto | Id de la estación con el prefijo `GHCND:`, como `GHCND:USC00040136` | Pendiente de confirmar |
| `attributes` | Texto | Marcas `a,S`: cantidad de días faltantes y código de la fuente. En `,7` no hay días faltantes informados | Pendiente de confirmar |
| `value` | Número | Valor de la variable; en `DX90`, la cantidad de días | Pendiente de confirmar |

La respuesta no trae el nombre de la estación.

### Opción B y definiciones de las variables

Son los campos del resumen mensual, con los nombres de la opción B. En la opción A, cada variable llega en `datatype` y su valor en `value`.

| Campo | Qué es | Columna de staging |
|---|---|---|
| `DATE` | Mes, como `2020-01` | Pendiente de confirmar |
| `STATION` | Id de la estación | Pendiente de confirmar |
| `NAME` | Nombre de la estación, si se pide con `includeStationName=true` | Pendiente de confirmar |
| `DX90` | Días del mes con máxima de 32,2 °C (90 °F) o más. Es la medida de calor extremo | Pendiente de confirmar |
| `DX70` | Días del mes con máxima de 21,1 °C o más | Pendiente de confirmar |
| `EMXT` | Temperatura máxima más alta del mes | Pendiente de confirmar |
| `TMAX` | Promedio de las máximas del mes | Pendiente de confirmar |

Las definiciones salen del [readme de GSOM](https://www.ncei.noaa.gov/pub/data/metadata/documents/GSOMReadme.txt). En las respuestas probadas de la opción B los números llegan como texto, así que habría que convertirlos; en la opción A, `value` llega como número.

## Límites, paginación y particularidades

**Opción A**

- Permite 5 pedidos por segundo y 10.000 por día.
- Cada pedido a `/data` cubre como máximo 1 año de datos diarios o 10 años de datos mensuales.
- `limit` vale 25 por defecto y llega hasta 1000; `offset` avanza las páginas. La respuesta informa `limit`, `count` y `offset` en `metadata.resultset`.
- En las respuestas reales, `offset` arranca en 1.
- `count` es el total de filas que cumplen la consulta, no las que vienen en la respuesta: California en 2020 con `DX90` da 6605, y con `limit=5` llegan 5. En la lista de estados da 51.

**Opción B**

- Límite de pedidos, paginación y período máximo: Pendiente de confirmar.
- El filtro por área (`bbox` o `boundingBox`) falló en las pruebas.

**Las dos opciones**

- GSOM no publica un mes si faltan más de 5 días, o más de 3 seguidos. Un mes ausente significa que faltan datos, no que hubo cero días de calor.
- Los datos son por estación y el análisis es por estado. Cómo se resumen las estaciones de cada estado: Pendiente de confirmar.
