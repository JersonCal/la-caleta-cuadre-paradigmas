# Cuadre de caja - La Caleta del Toro Loco

Abrir Google Colab: https://colab.research.google.com/github/JersonCal/la-caleta-cuadre-paradigmas/blob/main/ProyectoFinal_Colab.ipynb

Proyecto final del curso Lenguajes de Programación (UTP).

Sistema de cuadre de caja de un turno del restaurante La Caleta del Toro Loco usando tres paradigmas:

- Funcional (Haskell): `funcional/CuadreCaja.hs` y `funcional/CuadreCaja_Playground.hs`
- Lógico (Prolog): `logico/reglas.pl`, `logico/hechos.pl`, `logico/swish_completo.pl`
- Multiparadigma (Python): carpeta `multiparadigma/`

Los datos de la carpeta `data/` son simulados.

## Cómo ejecutar

```
pip install -r multiparadigma/requirements.txt
python multiparadigma/main.py --todo
runghc funcional/CuadreCaja.hs data
swipl logico/reglas.pl
```

En línea:
- Haskell Playground: pegar `funcional/CuadreCaja_Playground.hs`
- SWISH: pegar `logico/swish_completo.pl` y consultar `reporte.`
- Google Colab: abrir `ProyectoFinal_Colab.ipynb`
