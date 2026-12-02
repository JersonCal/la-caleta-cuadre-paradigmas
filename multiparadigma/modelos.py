import csv
from dataclasses import dataclass, field
from pathlib import Path

from comprobantes import Comprobante, crear_comprobante

TIPOS_CON_NOMBRE = ("Llevar", "Delivery")
LIMITE_APROBACION = 500.0
TOLERANCIA = 0.01


@dataclass
class LineaPedido:
    producto: str
    categoria: str
    cantidad: int
    precio_unit: float

    @property
    def subtotal(self) -> float:
        return self.cantidad * self.precio_unit


@dataclass
class Pedido:
    pedido_id: str
    hora: str
    mozo: str
    tipo: str
    comprobante: Comprobante
    lineas: list[LineaPedido] = field(default_factory=list)
    pagos: list[tuple[str, float]] = field(default_factory=list)

    @property
    def total(self) -> float:
        return sum(l.subtotal for l in self.lineas)

    @property
    def pagado(self) -> float:
        return sum(monto for _, monto in self.pagos)

    @property
    def saldo(self) -> float:
        return round(self.total - self.pagado, 2)

    def observaciones(self) -> list[str]:
        obs = [f"{self.comprobante.tipo}: {e}" for e in self.comprobante.validar()]
        if self.tipo in TIPOS_CON_NOMBRE and not self.comprobante.cliente:
            obs.append(f"pedido {self.tipo} sin nombre de cliente")
        if self.saldo > TOLERANCIA:
            obs.append(f"pago incompleto: faltan S/ {self.saldo:.2f}")
        elif self.saldo < -TOLERANCIA:
            obs.append(f"pago excedido: sobran S/ {-self.saldo:.2f}")
        return obs


@dataclass
class Egreso:
    egreso_id: str
    monto: float
    motivo: str
    aprobado: bool

    @property
    def requiere_aprobacion(self) -> bool:
        return self.monto > LIMITE_APROBACION


@dataclass
class Turno:
    turno_id: str
    fecha: str
    cajero: str
    apertura: float
    efectivo_contado: float
    pedidos: dict[str, Pedido] = field(default_factory=dict)
    egresos: list[Egreso] = field(default_factory=list)

    def cobrado_por_metodo(self) -> dict[str, float]:
        resumen: dict[str, float] = {}
        for p in self.pedidos.values():
            for metodo, monto in p.pagos:
                resumen[metodo] = resumen.get(metodo, 0.0) + monto
        return resumen

    @property
    def total_vendido(self) -> float:
        return sum(p.total for p in self.pedidos.values())

#calcula cuánto dinero físico debería haber en el cajón al cerrar.
    @property
    def efectivo_esperado(self) -> float:
        efectivo = self.cobrado_por_metodo().get("Efectivo", 0.0)
        return self.apertura + efectivo - sum(e.monto for e in self.egresos)

    @property
    def diferencia(self) -> float:
        return round(self.efectivo_contado - self.efectivo_esperado, 2)

    @property
    def estado(self) -> tuple[str, str]:
        d = self.diferencia
        if abs(d) < TOLERANCIA:
            return "CUADRA", "verde"
        return ("FALTA", "rojo") if d < 0 else ("SOBRA", "naranja")

    def alertas(self) -> list[str]:
        lista = [f"{p.pedido_id}: {o}" for p in self.pedidos.values() for o in p.observaciones()]
        lista += [f"{e.egreso_id}: egreso de S/ {e.monto:.2f} sin aprobacion del admin"
                  for e in self.egresos if e.requiere_aprobacion and not e.aprobado]
        estado, _ = self.estado
        if estado != "CUADRA":
            lista.append(f"Caja: {estado} S/ {abs(self.diferencia):.2f}")
        return lista

    def puede_cerrarse(self) -> bool:
        return len(self.alertas()) == 0


def cargar_turno(carpeta: str | Path = "data") -> Turno:
    carpeta = Path(carpeta)
    with open(carpeta / "turno.csv", encoding="utf-8") as f:
        t = next(csv.DictReader(f))
    turno = Turno(t["turno_id"], t["fecha"], t["cajero"],
                  float(t["apertura"]), float(t["efectivo_contado"]))

    with open(carpeta / "ventas.csv", encoding="utf-8") as f:
        for fila in csv.DictReader(f):
            pid = fila["pedido_id"]
            if pid not in turno.pedidos:
                comp = crear_comprobante(fila["comprobante"], fila["doc_tipo"],
                                         fila["doc_num"], fila["cliente"])
                turno.pedidos[pid] = Pedido(pid, fila["hora"], fila["mozo"], fila["tipo"], comp)
            turno.pedidos[pid].lineas.append(
                LineaPedido(fila["producto"], fila["categoria"],
                            int(fila["cantidad"]), float(fila["precio_unit"])))

    with open(carpeta / "pagos.csv", encoding="utf-8") as f:
        for fila in csv.DictReader(f):
            turno.pedidos[fila["pedido_id"]].pagos.append((fila["metodo"], float(fila["monto"])))

    with open(carpeta / "egresos.csv", encoding="utf-8") as f:
        turno.egresos = [Egreso(e["egreso_id"], float(e["monto"]), e["motivo"], e["aprobado"] == "SI")
                         for e in csv.DictReader(f)]
    return turno
