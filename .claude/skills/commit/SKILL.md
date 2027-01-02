---
name: commit
description: Hace un commit en este repositorio con sus reglas (mensaje en español, archivos agregados por nombre, sin secretos ni CLAUDE.md). No hace push.
disable-model-invocation: true
argument-hint: "[qué incluir o excluir]"
---

# Commit

Pedido de quien la invoca: $ARGUMENTS

## Estado actual

!`git status -sb`

## Pasos

1. Si la rama es `main` o `develop`, detenerse: nadie sube cambios directo a ninguna de las dos. Proponer crear una rama desde `develop`.
2. Leer `git diff`, `git diff --cached` y los archivos nuevos. Si hay cambios de temas distintos, proponer separarlos en varios commits.
3. Correr la revisión de archivos. Si informa un problema, detenerse y contarlo.

   ```bash
   python3 .claude/skills/preparar-pr/scripts/revisar_archivos.py
   ```

4. Agregar los archivos por nombre con `git add`, también los borrados. Nunca `git add .` ni `-A`. Nunca `CLAUDE.md`, `.env` ni `contexto/`, y `CLAUDE.md` tampoco va en `.gitignore`.
5. Hacer el commit con este formato:
   - En español.
   - Título: una línea corta que empiece con un verbo en infinitivo («Agregar», «Mover», «Separar») y diga qué cambia, sin punto final ni prefijos como `feat:`.
   - Cuerpo: opcional, separado por una línea en blanco. Solo si hace falta explicar qué se hizo o por qué.
   - Sin líneas `Co-Authored-By` ni «Generated with Claude Code». El uso de IA se declara en `docs/uso-de-ia.md`.
6. Mostrar el commit con `git log -1 --stat` y el estado final.

No hacer push, salvo que se pida.
