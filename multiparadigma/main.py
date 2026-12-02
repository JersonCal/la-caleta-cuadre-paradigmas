import os
import sys
from pathlib import Path


RAIZ = Path(__file__).resolve().parent.parent
os.chdir(RAIZ)
sys.path.insert(0, str(RAIZ / "multiparadigma"))

import analisis        
import exportar_prolog 
import integracion     
from modelos import cargar_turno


def mostrar_resumen(turno):
    estado, color = turno.estado
    print("=" * 50)
    print(" CIERRE DE TURNO - PYTHON (multiparadigma)")
    print(f" Turno: {turno.turno_id}  Fecha: {turno.fecha}  Cajero(a): {turno.cajero}")
    print("=" * 50)
    print(f"  Pedidos atendidos     {len(turno.pedidos):>10}")
    print(f"  Total vendido         {turno.total_vendido:>10.2f}")
    for metodo, monto in sorted(turno.cobrado_por_metodo().items(), key=lambda x: -x[1]):
        print(f"  Cobrado {metodo:<13} {monto:>10.2f}")
    print(f"  Efectivo esperado     {turno.efectivo_esperado:>10.2f}")
    print(f"  Efectivo contado      {turno.efectivo_contado:>10.2f}")
    print(f"  Estado de caja        {estado} ({color}) diferencia {turno.diferencia:+.2f}")


def mostrar_alertas(turno):
    alertas = turno.alertas()
    print(f"\nAlertas del turno ({len(alertas)}):")
    for a in alertas:
        print("  -", a)
    print("\n" + ("El turno PUEDE cerrarse." if turno.puede_cerrarse()
                  else "El turno NO puede cerrarse hasta resolver las alertas."))


def mostrar_analisis():
    ventas, pagos = analisis.cargar_dataframes()
    est = analisis.estadisticas_ticket(ventas)
    print("\nEstadisticas del ticket por pedido (numpy):")
    for k, v in est.items():
        print(f"  {k:<22} {v:>10.2f}")
    tablas = analisis.reportes(ventas, pagos)
    print("\nVentas por categoria (pandas):")
    print(tablas["categoria"].to_string())
    print("\nVentas por hora del turno:")
    print(tablas["hora"].to_string())
    archivos = analisis.exportar(tablas)
    print("\n>> Archivos generados:", ", ".join(str(a) for a in archivos))


def ejecutar_todo(turno):
    mostrar_resumen(turno)
    mostrar_alertas(turno)
    mostrar_analisis()
    exportar_prolog.exportar(turno)
    integracion.validacion_cruzada(turno)


def menu():
    turno = cargar_turno("data")
    opciones = {
        "1": ("Resumen del cierre de turno", lambda: mostrar_resumen(turno)),
        "2": ("Alertas y validacion de comprobantes", lambda: mostrar_alertas(turno)),
        "3": ("Analisis de ventas (numpy + pandas)", mostrar_analisis),
        "4": ("Exportar hechos para Prolog", lambda: print(exportar_prolog.exportar(turno))),
        "5": ("Integrar los 3 paradigmas", lambda: integracion.validacion_cruzada(turno)),
    }
    while True:
        print("\n--- LA CALETA DEL TORO LOCO | Cuadre de caja ---")
        for clave, (texto, _) in opciones.items():
            print(f" {clave}. {texto}")
        print(" 0. Salir")
        eleccion = input("Elija una opcion: ").strip()
        if eleccion == "0":
            break
        if eleccion in opciones:
            opciones[eleccion][1]()
        else:
            print("Opcion no valida.")


if __name__ == "__main__":
    if "--todo" in sys.argv:
        ejecutar_todo(cargar_turno("data"))
    else:
        menu()
