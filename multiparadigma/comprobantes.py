class Comprobante:

    tipo = "Comprobante"

    def __init__(self, doc_tipo: str, doc_num: str, cliente: str):
        self.doc_tipo = doc_tipo.strip().upper()
        self.doc_num = doc_num.strip()
        self.cliente = cliente.strip()

    def validar(self) -> list[str]:
        return []

    def es_valido(self) -> bool:
        return len(self.validar()) == 0


    @staticmethod
    def _dni_ok(num: str) -> bool:
        return len(num) == 8 and num.isdigit()

    @staticmethod
    def _ruc_ok(num: str) -> bool:
        return len(num) == 11 and num.isdigit() and num[:2] in ("10", "20")

    def __str__(self) -> str:
        return f"{self.tipo}({self.doc_tipo or '-'} {self.doc_num or '-'}, {self.cliente or 'sin nombre'})"


class Ticket(Comprobante):
    tipo = "Ticket"


class Boleta(Comprobante):
    tipo = "Boleta"

    def validar(self) -> list[str]:
        errores = []
        if self.doc_tipo == "DNI" and not self._dni_ok(self.doc_num):
            errores.append("DNI invalido")
        elif self.doc_tipo == "RUC" and not self._ruc_ok(self.doc_num):
            errores.append("RUC invalido")
        elif self.doc_tipo not in ("DNI", "RUC"):
            errores.append("falta documento del cliente")
        if not self.cliente:
            errores.append("falta nombre del cliente")
        return errores


#revisa si una factura está bien emitida y devuelve la lista de errores. Si la lista está vacía, la factura es válida.
class Factura(Comprobante):
    tipo = "Factura"

    def validar(self) -> list[str]:
        errores = []
        if self.doc_tipo != "RUC":
            errores.append(f"factura exige RUC (se registro {self.doc_tipo or 'nada'})")
        elif not self._ruc_ok(self.doc_num):
            errores.append("RUC invalido")
        if not self.cliente:
            errores.append("falta razon social")
        return errores


TIPOS = {"Ticket": Ticket, "Boleta": Boleta, "Factura": Factura}


def crear_comprobante(tipo: str, doc_tipo: str, doc_num: str, cliente: str) -> Comprobante:
    clase = TIPOS.get(tipo, Comprobante)
    return clase(doc_tipo, doc_num, cliente)
