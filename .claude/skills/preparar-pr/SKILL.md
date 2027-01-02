---
name: preparar-pr
description: Corre los chequeos del CI sobre lo que cambió, revisa secretos y enlaces, y redacta el pull request hacia develop. Solo lo abre si se confirma.
disable-model-invocation: true
---

# Preparar el pull request

## Estado actual

!`git status -sb`

## 1. Revisar la rama

1. Si la rama es `main` o `develop`, detenerse.
2. Correr `git fetch origin`.
3. Si hay cambios sin commitear, preguntar si se commitean primero (con `/commit`) o quedan afuera.
4. Si la rama está atrasada respecto de `origin/develop`, avisar y preguntar antes de hacer `git merge origin/develop`.

Lo que entra en el PR es `git diff --name-only origin/develop...HEAD`.

## 2. Correr los chequeos

Solo los de las carpetas que cambiaron. Son los mismos de los workflows en `.github/workflows/`: si un workflow cambia, manda el workflow.

| Si cambió | Comandos |
|---|---|
| `pyproject.toml`, `uv.lock`, `orchestration/`, `tests/` o `heat_fire/` | `uv sync --locked` |
| `heat_fire/` | Desde `heat_fire/`: `uv run --locked dbt deps` y `uv run --locked dbt parse` |
| `orchestration/` o `tests/` | `uv run --locked pytest`. Sin tests termina con código 5: decirlo, no es un fallo |
| `airbyte/` con archivos YAML | `uvx yamllint@1.38.0 -d relaxed airbyte/` |
| `terraform/arranque.sh` | `bash -n terraform/arranque.sh` |
| `terraform/` | El bloque de abajo |

```bash
# carpeta de datos temporal, para no tocar el backend ya inicializado
export TF_DATA_DIR=$(mktemp -d)
terraform -chdir=terraform fmt -check -recursive
terraform -chdir=terraform init -backend=false -input=false
terraform -chdir=terraform validate
```

Si Terraform no está instalado, usar la imagen de Docker `hashicorp/terraform`. No correr `plan` ni `apply`.

## 3. Revisar los archivos

```bash
python3 .claude/skills/preparar-pr/scripts/revisar_archivos.py --base origin/develop
```

Si algún chequeo falla, detenerse y contar cuál y por qué. No abrir el PR.

## 4. Redactar el PR

Completar la plantilla `.github/pull_request_template.md`, en español:

- **Qué cambia** y **Por qué**: a partir de los commits y del diff, para alguien del grupo que no vio el trabajo.
- **Cómo se probó:** solo lo que se corrió de verdad. Lo que no se pudo probar se dice.
- **Checklist:** marcar solo lo que se cumple.

Sin líneas de atribución a la IA. Si parte del cambio se hizo con IA y no figura en `docs/uso-de-ia.md`, proponer agregarlo.

## 5. Abrir

Mostrar el título y el texto, y esperar la confirmación. Recién entonces:

- `git push -u origin <rama>`
- `gh pr create --base develop`, con ese título y ese texto.

Para saber si la rama ya tiene un PR, usar `gh pr view --json number,state,url`. Si hay uno abierto, el push lo actualiza: ofrecer actualizar el título y el texto con la API, porque `gh pr view` sin `--json` y `gh pr edit` fallan en algunas versiones de `gh`.

```bash
gh api -X PATCH "repos/{owner}/{repo}/pulls/<número>" -f title="<título>" -F body=@<archivo con el texto>
```

El grupo abre un PR por día, y cada uno necesita la aprobación de otro integrante.
