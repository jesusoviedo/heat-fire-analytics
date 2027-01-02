# Cómo contribuir

## Ramas

- `main` es producción: es lo que se entrega y se despliega en GCP.
- `develop` es desarrollo: ahí se integra el trabajo de todo el equipo.

Nadie sube cambios directo a ninguna de las dos.

## Cómo aportar

1. Crear una rama con tu nombre desde `develop`. Por ejemplo, `jesus`.
2. Abrir un pull request (PR) por día hacia `develop`, y unirlo con el método Merge.
3. Después de cada merge, actualizar la rama:

```bash
git fetch origin
git merge origin/develop
```

A `main` solo se llega con un PR desde `develop`.

## Revisión

- Cada PR necesita 1 aprobación de alguien que no sea su autor.
- Si se suben commits nuevos, la aprobación se pierde y hay que pedirla otra vez.
- En `main` y `develop` no se puede borrar la rama ni forzar un push.

## Antes de abrir el PR

Quien use Claude Code puede escribir `/preparar-pr`, que corre los chequeos del CI y redacta el PR (ver [uso de IA](docs/uso-de-ia.md)).

Correr los tests:

```bash
# Pendiente: el Makefile todavía no tiene un comando para correr los tests
```
