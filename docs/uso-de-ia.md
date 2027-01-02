# Uso de inteligencia artificial

En este proyecto se usan herramientas de IA como apoyo. Las decisiones las toman los integrantes del grupo.

## Herramienta

[Claude Code](https://code.claude.com/docs), de Anthropic, dentro de VS Code. El trabajo se reparte entre modelos: Claude Opus en modo plan, Claude Sonnet para escribir y Claude Haiku para buscar y leer archivos.

## Para qué se usó

Hasta el 02/01/2027:

| Parte | Qué hizo la IA | Qué hicieron las personas |
|---|---|---|
| Estructura del repositorio | Crear carpetas, archivos base y README | Definir el stack y las carpetas |
| Fichas de las fuentes | Redactarlas y probar llamadas a las APIs | Aportar los datos, pedir el token y elegir la API de NOAA |
| README, diagrama, portada e insignias | Redactar y dibujar los SVG | Elegir el título y revisar |
| Guía de contribución y plantilla de PR | Redactarlas | Definir las reglas de ramas y revisión, y configurarlas en GitHub |
| Workflows de GitHub Actions | Escribirlos | Definir qué revisa cada uno |
| Terraform, Makefile y script de arranque | Proponer el diseño y escribirlo | Elegir la máquina, el acceso y el costo |
| Guía de despliegue en GCP | Redactarla a partir de notas | Ejecutar los pasos en GCP y registrar los resultados |
| Skills de Claude Code | Escribirlas | Elegir cuáles crear |

El uso de IA de los demás integrantes: Pendiente. Cada uno agrega sus filas.

## Cómo se controla

- En los cambios grandes, la IA presenta un plan y una persona lo aprueba antes de que se escriba nada.
- El CI revisa cada pull request.
- La regla de `develop` y `main` exige la aprobación de alguien que no sea el autor.
- Lo que no se probó se marca como tal en la documentación, y lo que falta saber queda como «Pendiente de confirmar» en lugar de inventarlo.
- Ningún token ni contraseña va en los archivos: van en `.env`, que git ignora.

Los commits no llevan líneas de atribución a la IA: su uso se declara en este documento.

## Skills del proyecto

Están en [.claude/skills/](../.claude/skills/) y las puede usar cualquier integrante con Claude Code.

| Skill | Para qué | Cómo se activa |
|---|---|---|
| [commit](../.claude/skills/commit/SKILL.md) | Commit con las reglas del proyecto | Con `/commit` |
| [preparar-pr](../.claude/skills/preparar-pr/SKILL.md) | Chequeos del CI, revisión de archivos y texto del PR | Con `/preparar-pr` |
| [modelo-dbt](../.claude/skills/modelo-dbt/SKILL.md) | Modelos de dbt con su estilo, tests y documentación | Con `/modelo-dbt`, o sola al pedir un modelo |
| [conector-airbyte](../.claude/skills/conector-airbyte/SKILL.md) | Revisión del YAML de un conector | Con `/conector-airbyte`, o sola al cambiar un conector |
