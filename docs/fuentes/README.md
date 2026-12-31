# Fuentes de datos

El proyecto une dos fuentes por estado de EE. UU. y mes: NOAA aporta los días de calor extremo y NASA EONET, los incendios.

| | NOAA | NASA EONET |
|---|---|---|
| Qué aporta | Días de calor extremo por mes (`DX90`) | Eventos de incendios |
| Acceso | CDO API v2, con token gratis, o Access Data Service, sin token | Sin key |
| Detalle | Una fila por estación y mes | Un evento por incendio, con fecha y coordenadas |
| Estado de EE. UU. | CDO permite filtrar por estado; Access Data Service, no | No lo trae: se obtiene de las coordenadas |
| Desde cuándo | Pendiente de confirmar | Junio de 2015 |
| Pruebas | Access Data Service probada; CDO pendiente del token | Probada |
| Ficha | [noaa_cdo.md](noaa_cdo.md) | [nasa_eonet.md](nasa_eonet.md) |
| Respuesta de ejemplo | [noaa_ads_daily_ejemplo.json](ejemplos/noaa_ads_daily_ejemplo.json) | [eonet_wildfires_ejemplo.json](ejemplos/eonet_wildfires_ejemplo.json) |

Airbyte no tiene un conector oficial para ninguna de las dos. Los conectores se arman con Connector Builder y se guardan como YAML, sin keys, en [airbyte/](../../airbyte/README.md).

**Decisión abierta:** cuál de las dos APIs de NOAA usa el conector. La comparación está en [su ficha](noaa_cdo.md#qué-es-y-para-qué-la-usamos).
