# Cómo contribuir

## Ramas

- `main` es producción: es lo que se entrega y se despliega en GCP.
- `develop` es desarrollo: ahí se integra el trabajo de todo el equipo.

Nadie sube cambios directo a ninguna de las dos.

## Cómo aportar

1. Crear una rama desde `develop`, una por tarea, con el prefijo `feature/`, `fix/` o `docs/`. Por ejemplo, `feature/airbyte-eonet`.
2. Abrir un pull request (PR) hacia `develop`.

A `main` solo se llega con un PR desde `develop`.

## Revisión

- Cada PR necesita 1 aprobación de alguien que no sea su autor.
- Si se suben commits nuevos, la aprobación se pierde y hay que pedirla otra vez.
- En `main` y `develop` no se puede borrar la rama ni forzar un push.

## Antes de abrir el PR

Correr los tests:

```bash
# Pendiente: el Makefile todavía no tiene un comando para correr los tests
```
