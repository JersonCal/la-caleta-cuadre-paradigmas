from pathlib import Path

from modelos import Turno


def _atomo(texto: str) -> str:
    texto = texto.strip()
    if not texto:
        return "ninguno"
    return "'" + texto.replace("'", "\\'") + "'"


def _num(x: float) -> str:
    return str(int(x)) if float(x).is_integer() else f"{x:.2f}"


def generar_hechos(turno: Turno) -> str:
    out = []
    out.append(f"turno({_atomo(turno.turno_id)}, {_atomo(turno.cajero)}, "
               f"{_num(turno.apertura)}, {_num(turno.efectivo_contado)}).")
    out.append("")
    out.append("% pedido(Id, Tipo, Comprobante, TipoDoc, NumDoc, Cliente).")
    for p in turno.pedidos.values():
        c = p.comprobante
        out.append(f"pedido({p.pedido_id.lower()}, {p.tipo.lower()}, {c.tipo.lower()}, "
                   f"{c.doc_tipo.lower() or 'ninguno'}, {_atomo(c.doc_num)}, {_atomo(c.cliente)}).")
    out.append("")
    out.append("% linea(Pedido, Producto, Categoria, Cantidad, PrecioUnit).")
    for p in turno.pedidos.values():
        for l in p.lineas:
            out.append(f"linea({p.pedido_id.lower()}, {_atomo(l.producto)}, {_atomo(l.categoria)}, "
                       f"{l.cantidad}, {_num(l.precio_unit)}).")
    out.append("")
    out.append("% pago(Pedido, Metodo, Monto).")
    for p in turno.pedidos.values():
        for metodo, monto in p.pagos:
            out.append(f"pago({p.pedido_id.lower()}, {metodo.lower()}, {_num(monto)}).")
    out.append("")
    out.append("% egreso(Id, Monto, Motivo, Aprobado).")
    for e in turno.egresos:
        out.append(f"egreso({e.egreso_id.lower()}, {_num(e.monto)}, {_atomo(e.motivo)}, "
                   f"{'si' if e.aprobado else 'no'}).")
    return "\n".join(out) + "\n"


def exportar(turno: Turno, carpeta_logico="logico") -> list[Path]:
    carpeta = Path(carpeta_logico)
    hechos = generar_hechos(turno)
    ruta_hechos = carpeta / "hechos.pl"
    ruta_hechos.write_text(hechos, encoding="utf-8")

    reglas = (carpeta / "reglas.pl").read_text(encoding="utf-8")

    reglas_sin_consult = "\n".join(l for l in reglas.splitlines()
                                   if not l.strip().startswith(":- ensure_loaded"))
    ruta_swish = carpeta / "swish_completo.pl"
    ruta_swish.write_text("% Archivo para pegar completo en https://swish.swi-prolog.org\n\n"
                          + hechos + "\n" + reglas_sin_consult + "\n", encoding="utf-8")
    return [ruta_hechos, ruta_swish]
