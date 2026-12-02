import csv
import shutil
import subprocess
from pathlib import Path

from modelos import Turno


def ejecutar_haskell(carpeta_datos="data") -> dict[str, float] | None:
    if not shutil.which("runghc"):
        print("  [aviso] runghc no esta instalado: se omite Haskell")
        return None
    r = subprocess.run(["runghc", "funcional/CuadreCaja.hs", carpeta_datos],
                       capture_output=True, text=True)
    if r.returncode != 0:
        print("  [error Haskell]", r.stderr.strip()[:300])
        return None
    with open("salidas/cuadre_funcional.csv", encoding="utf-8") as f:
        return {fila["clave"]: float(fila["valor"]) for fila in csv.DictReader(f)}


def ejecutar_prolog() -> list[tuple[str, str]] | None:
    if not shutil.which("swipl"):
        print("  [aviso] swipl no esta instalado: se omite Prolog")
        return None
    r = subprocess.run(["swipl", "-q", "-g", "alertas_csv", "-t", "halt", "logico/reglas.pl"],
                       capture_output=True, text=True)
    if r.returncode != 0:
        print("  [error Prolog]", r.stderr.strip()[:300])
        return None
    return [tuple(l.split(";", 1)) for l in r.stdout.splitlines() if ";" in l]


def validacion_cruzada(turno: Turno) -> None:
    print("\n=== INTEGRACION DE PARADIGMAS ===")
    hs = ejecutar_haskell()
    pl = ejecutar_prolog()

    print("\nComparacion de calculos (Python vs Haskell):")
    if hs:
        pares = [("Total vendido", turno.total_vendido, hs["total_vendido"]),
                 ("Efectivo esperado", turno.efectivo_esperado, hs["efectivo_esperado"]),
                 ("Diferencia de caja", turno.diferencia, hs["diferencia"])]
        for nombre, py, h in pares:
            ok = "OK" if abs(py - h) < 0.01 else "NO COINCIDE"
            print(f"  {nombre:<20} Python {py:10.2f} | Haskell {h:10.2f}  -> {ok}")

    print("\nComparacion de alertas (Python vs Prolog):")
    alertas_py = turno.alertas()
    if pl is not None:


        ids_py = {a.split(":")[0].upper() for a in alertas_py}
        ids_pl = {"CAJA" if tipo == "descuadre_caja" else detalle.split()[0].upper()
                  for tipo, detalle in pl}
        ok = "OK" if ids_py == ids_pl else f"REVISAR (diferencia: {ids_py ^ ids_pl})"
        print(f"  Elementos observados por Python: {sorted(ids_py)}")
        print(f"  Elementos observados por Prolog: {sorted(ids_pl)}  -> {ok}")
        for tipo, detalle in pl:
            print(f"   [Prolog] {tipo}: {detalle}")
