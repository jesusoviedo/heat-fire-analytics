#!/usr/bin/env python3
"""Revisa los archivos cambiados antes de un commit o un pull request.

Busca valores secretos de .env, correos personales, enlaces locales rotos en
Markdown y archivos que nunca se commitean. Se corre desde cualquier carpeta del
repositorio:

    python3 .claude/skills/preparar-pr/scripts/revisar_archivos.py [--base origin/develop]
"""

import argparse
import os
import re
import subprocess
import sys
from pathlib import Path

PROHIBIDOS = ("CLAUDE.md", ".env", "contexto/", ".claude/settings.local.json")
NOMBRE_SECRETO = re.compile("TOKEN|SECRET|PASSWORD|KEY|CLIENT|CONN")
CORREO = re.compile(r"[\w.%+-]+@[\w-]+(?:\.[\w-]+)*\.[A-Za-z]{2,}")
CORREO_PERMITIDO = re.compile(
    r"^(git|noreply)@|gserviceaccount\.com$|@example\.com$|noreply\.github\.com$"
)
ENLACE = re.compile(r"\]\(([^)\s#]+)")
CODIGO = re.compile(r"```.*?```|`[^`\n]*`", re.DOTALL)


def git(*argumentos):
    """Ejecuta git y parte su salida por el carácter nulo.

    Args:
        *argumentos (str): argumentos de git.

    Returns:
        list: rutas o valores de la salida, sin vacíos.

    Raises:
        subprocess.CalledProcessError: si git falla, por ejemplo si la base no existe.
    """
    salida = subprocess.run(
        ["git", *argumentos], capture_output=True, text=True, check=True
    ).stdout
    return [parte for parte in salida.split("\0") if parte.strip()]


def es_prohibido(ruta):
    """Indica si un archivo no debe llegar nunca a un commit.

    Args:
        ruta (str): ruta relativa a la raíz del repositorio.

    Returns:
        bool: True si la ruta está en la lista de prohibidos.
    """
    return any(
        ruta.startswith(prohibido) if prohibido.endswith("/") else ruta == prohibido
        for prohibido in PROHIBIDOS
    )


def leer_secretos():
    """Lee de .env las variables que por su nombre guardan un secreto.

    Returns:
        dict: valor (str) de cada variable secreta, por nombre. Vacío si no hay .env.
    """
    env = Path(".env")
    if not env.exists():
        return {}
    secretos = {}
    for linea in env.read_text().splitlines():
        nombre, _, valor = linea.strip().partition("=")
        valor = valor.strip("\"'")
        # Los valores cortos darían coincidencias casuales
        if not nombre.startswith("#") and NOMBRE_SECRETO.search(nombre) and len(valor) >= 8:
            secretos[nombre] = valor
    return secretos


def revisar(ruta, secretos):
    """Busca problemas dentro de un archivo.

    Args:
        ruta (str): ruta relativa a la raíz del repositorio.
        secretos (dict): valor de cada variable secreta, por nombre.

    Returns:
        list: un mensaje (str) por problema. Nunca incluye el valor de un secreto.
    """
    texto = Path(ruta).read_text(errors="ignore")
    problemas = [
        f"{ruta}: contiene el valor de {nombre}, definido en .env"
        for nombre, valor in secretos.items()
        if valor in texto
    ]
    problemas += [
        f"{ruta}: correo personal"
        for correo in set(CORREO.findall(texto))
        if not CORREO_PERMITIDO.search(correo)
    ]
    if ruta.endswith(".md"):
        for enlace in ENLACE.findall(CODIGO.sub("", texto)):
            if enlace.startswith(("http:", "https:", "mailto:", "/")):
                continue
            if not (Path(ruta).parent / enlace).exists():
                problemas.append(f"{ruta}: enlace roto a {enlace}")
    return problemas


def main():
    """Revisa los cambios e informa los problemas.

    Returns:
        int: 0 si no hay problemas y 1 si hay alguno.
    """
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--base", help="rama contra la que se compara, como origin/develop")
    base = parser.parse_args().base

    raiz = subprocess.run(
        ["git", "rev-parse", "--show-toplevel"], capture_output=True, text=True, check=True
    ).stdout.strip()
    os.chdir(raiz)

    en_commit = set(git("diff", "--cached", "--name-only", "-z", "--diff-filter=d"))
    if base:
        en_commit |= set(git("diff", "--name-only", "-z", "--diff-filter=d", f"{base}...HEAD"))
    sin_preparar = set(git("diff", "--name-only", "-z", "--diff-filter=d"))
    nuevos = set(git("ls-files", "--others", "--exclude-standard", "-z"))

    problemas = [
        f"{ruta}: no se commitea" for ruta in sorted(en_commit) if es_prohibido(ruta)
    ]
    archivos = sorted(
        ruta
        for ruta in en_commit | sin_preparar | nuevos
        if not es_prohibido(ruta) and Path(ruta).is_file()
    )
    secretos = leer_secretos()
    for ruta in archivos:
        problemas += revisar(ruta, secretos)

    print("\n".join(problemas) or f"Sin problemas en {len(archivos)} archivos.")
    if not secretos:
        print("Aviso: no hay .env con secretos, así que no se buscaron sus valores.")
    return 1 if problemas else 0


if __name__ == "__main__":
    sys.exit(main())
