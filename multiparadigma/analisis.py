from pathlib import Path

import numpy as np
import pandas as pd

SALIDAS = Path("salidas")


def cargar_dataframes(carpeta="data") -> tuple[pd.DataFrame, pd.DataFrame]:
    ventas = pd.read_csv(Path(carpeta) / "ventas.csv", dtype={"doc_num": str})
    pagos = pd.read_csv(Path(carpeta) / "pagos.csv")
    ventas["subtotal"] = ventas["cantidad"] * ventas["precio_unit"]


    h = ventas["hora"].str.slice(0, 2).astype(int)
    ventas["hora_turno"] = np.where(h < 6, h + 24, h)
    return ventas, pagos


def estadisticas_ticket(ventas: pd.DataFrame) -> dict[str, float]:
    totales = ventas.groupby("pedido_id")["subtotal"].sum().to_numpy()
    return {
        "pedidos": int(totales.size),
        "ticket_promedio": float(np.mean(totales)),
        "ticket_mediana": float(np.median(totales)),
        "desviacion_estandar": float(np.std(totales, ddof=1)),
        "ticket_minimo": float(np.min(totales)),
        "ticket_maximo": float(np.max(totales)),
        "percentil_75": float(np.percentile(totales, 75)),
    }


def reportes(ventas: pd.DataFrame, pagos: pd.DataFrame) -> dict[str, pd.DataFrame]:
    por_categoria = (ventas.groupby("categoria")
                     .agg(unidades=("cantidad", "sum"), ventas=("subtotal", "sum"))
                     .sort_values("ventas", ascending=False))
    por_categoria["participacion_%"] = (100 * por_categoria["ventas"] / por_categoria["ventas"].sum()).round(1)

    por_hora = (ventas.groupby("hora_turno")["subtotal"].sum().rename("ventas").to_frame())
    por_hora.index = [f"{h % 24:02d}:00" for h in por_hora.index]

    por_metodo = pagos.groupby("metodo")["monto"].sum().sort_values(ascending=False).to_frame()
    por_tipo = ventas.groupby("tipo")["subtotal"].sum().sort_values(ascending=False).to_frame("ventas")
    por_mozo = (ventas.groupby("mozo")
                .agg(pedidos=("pedido_id", "nunique"), ventas=("subtotal", "sum")))
    top_platos = (ventas[ventas["categoria"] != "Envases"]
                  .groupby("producto")["cantidad"].sum().nlargest(5).to_frame("unidades"))
    return {"categoria": por_categoria, "hora": por_hora, "metodo": por_metodo,
            "tipo_pedido": por_tipo, "mozo": por_mozo, "top_platos": top_platos}


def exportar(tablas: dict[str, pd.DataFrame]) -> list[Path]:
    SALIDAS.mkdir(exist_ok=True)
    archivos = []
    excel = SALIDAS / "reporte_turno.xlsx"
    with pd.ExcelWriter(excel) as xw:
        for nombre, df in tablas.items():
            df.to_excel(xw, sheet_name=nombre[:31])
    archivos.append(excel)
    try:
        import matplotlib
        matplotlib.use("Agg")
        import matplotlib.pyplot as plt

        fig, ejes = plt.subplots(1, 2, figsize=(11, 4))
        cat = tablas["categoria"]["ventas"].sort_values()
        ejes[0].barh(cat.index, cat.values, color="#2f6f8f")
        ejes[0].set_title("Ventas por categoria (S/)")
        hora = tablas["hora"]["ventas"]
        ejes[1].plot(hora.index, hora.values, marker="o", color="#c0562b")
        ejes[1].set_title("Ventas por hora del turno (S/)")
        for e in ejes:
            e.spines[["top", "right"]].set_visible(False)
        fig.tight_layout()
        png = SALIDAS / "graficos_turno.png"
        fig.savefig(png, dpi=150)
        plt.close(fig)
        archivos.append(png)
    except ImportError:
        pass
    return archivos
