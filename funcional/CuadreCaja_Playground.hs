module Main where

import Data.List (sortBy, sortOn)
import Data.Ord (comparing, Down (..))
import Text.Printf (printf)

type Grupo k = [(k, Double)]

insertarSuma :: Eq k => k -> Double -> Grupo k -> Grupo k
insertarSuma k v [] = [(k, v)]
insertarSuma k v ((k2, v2) : resto)
  | k == k2   = (k2, v2 + v) : resto
  | otherwise = (k2, v2) : insertarSuma k v resto

buscar :: Eq k => k -> Grupo k -> Double
buscar k g = maybe 0 id (lookup k g)

data Linea = Linea
  { lPedido      :: String
  , lHora        :: String
  , lMozo        :: String
  , lTipo        :: String
  , lComprobante :: String
  , lProducto    :: String
  , lCategoria   :: String
  , lCantidad    :: Int
  , lPrecio      :: Double
  }

data Pago   = Pago   { pPedido :: String, pMetodo :: String, pMonto :: Double }
data Egreso = Egreso { eId :: String, eMonto :: Double, eMotivo :: String, eAprobado :: Bool }
data Turno  = Turno  { tId :: String, tCajero :: String, tApertura :: Double, tContado :: Double }

data Estado = Cuadra | Falta Double | Sobra Double

separar :: Char -> String -> [String]
separar c s = case break (== c) s of
  (campo, [])       -> [campo]
  (campo, _ : rest) -> campo : separar c rest

filas :: String -> [[String]]
filas = map (separar ',') . filter (not . null) . drop 1 . lines . filter (/= '\r')

aLinea :: [String] -> Maybe Linea
aLinea [p, h, m, t, c, _, _, _, prod, cat, q, pr] =
  Just (Linea p h m t c prod cat (read q) (read pr))
aLinea _ = Nothing

aPago :: [String] -> Maybe Pago
aPago [p, m, x] = Just (Pago p m (read x))
aPago _         = Nothing

aEgreso :: [String] -> Maybe Egreso
aEgreso [i, x, mot, ap] = Just (Egreso i (read x) mot (ap == "SI"))
aEgreso _               = Nothing

aTurno :: [String] -> Maybe Turno
aTurno [i, _, caj, ap, cont] = Just (Turno i caj (read ap) (read cont))
aTurno _                     = Nothing

convertir :: ([String] -> Maybe a) -> [String] -> [a]
convertir f lineasCsv = [x | Just x <- map f (filas (unlines lineasCsv))]

subtotal :: Linea -> Double
subtotal l = fromIntegral (lCantidad l) * lPrecio l

totalVentas :: [Linea] -> Double
totalVentas = sum . map subtotal

agruparSuma :: Ord k => (a -> k) -> (a -> Double) -> [a] -> Grupo k
agruparSuma clave valor = sortOn fst . foldr (\x acc -> insertarSuma (clave x) (valor x) acc) []

ventasPorCategoria, unidadesPorCategoria, ventasPorMozo, totalPorPedido :: [Linea] -> Grupo String
ventasPorCategoria   = agruparSuma lCategoria subtotal
unidadesPorCategoria = agruparSuma lCategoria (fromIntegral . lCantidad)
ventasPorMozo        = agruparSuma lMozo subtotal
totalPorPedido       = agruparSuma lPedido subtotal

pagosPorMetodo, pagadoPorPedido :: [Pago] -> Grupo String
pagosPorMetodo  = agruparSuma pMetodo pMonto
pagadoPorPedido = agruparSuma pPedido pMonto

filtrarPor :: (Linea -> String) -> String -> [Linea] -> [Linea]
filtrarPor campo valor = filter ((== valor) . campo)

topProductos :: Int -> [Linea] -> [(String, Double)]
topProductos n = take n . sortBy (comparing (Down . snd))
               . agruparSuma lProducto (fromIntegral . lCantidad)
               . filter ((/= "Envases") . lCategoria)

pedidosDescuadrados :: [Linea] -> [Pago] -> [(String, Double)]
pedidosDescuadrados ls ps =
  filter (\(_, d) -> abs d > 0.005) saldos
  where
    pagado  = pagadoPorPedido ps
    saldos  = [ (p, t - buscar p pagado) | (p, t) <- totalPorPedido ls ]

efectivoEsperado :: Turno -> [Pago] -> [Egreso] -> Double
efectivoEsperado t ps es = tApertura t + efectivoVentas - totalEgresos
  where
    efectivoVentas = buscar "Efectivo" (pagosPorMetodo ps)
    totalEgresos   = sum (map eMonto es)

--compara lo que debería haber en caja con lo que hay, y da un veredicto.
estadoCaja :: Double -> Double -> Estado
estadoCaja esperado contado
  | abs d < 0.005 = Cuadra
  | d < 0         = Falta (abs d)
  | otherwise     = Sobra d
  where d = contado - esperado

describir :: Estado -> String
describir Cuadra    = "CUADRA (verde)"
describir (Falta x) = printf "FALTA S/ %.2f (rojo)" x
describir (Sobra x) = printf "SOBRA S/ %.2f (naranja)" x

diferencia :: Estado -> Double
diferencia Cuadra    = 0
diferencia (Falta x) = negate x
diferencia (Sobra x) = x

indicadores :: [(String, [Linea] -> Double)]
indicadores =
  [ ("Total vendido (S/)",         totalVentas)
  , ("Numero de pedidos",          fromIntegral . length . totalPorPedido)
  , ("Ticket promedio (S/)",       \ls -> totalVentas ls / max 1 (fromIntegral (length (totalPorPedido ls))))
  , ("Ventas en mesa (S/)",        totalVentas . filtrarPor lTipo "Mesa")
  , ("Ventas para llevar (S/)",    totalVentas . filtrarPor lTipo "Llevar")
  , ("Ventas por delivery (S/)",   totalVentas . filtrarPor lTipo "Delivery")
  ]

imprimirMapa :: String -> Grupo String -> IO ()
imprimirMapa titulo m = do
  putStrLn ("\n" ++ titulo)
  mapM_ (\(k, v) -> printf "  %-22s %10.2f\n" k v) (sortBy (comparing (Down . snd)) m)

main :: IO ()
main = do
  let ls = convertir aLinea  ventasCsv
      ps = convertir aPago   pagosCsv
      es = convertir aEgreso egresosCsv
      ts = convertir aTurno  turnoCsv
  case ts of
    [] -> putStrLn "No se encontro el turno en turno.csv"
    (t : _) -> do
      let esperado = efectivoEsperado t ps es
          estado   = estadoCaja esperado (tContado t)
      putStrLn "=================================================="
      putStrLn " CUADRE DE CAJA - PARADIGMA FUNCIONAL (Haskell)"
      printf   " Turno: %s   Cajero(a): %s\n" (tId t) (tCajero t)
      putStrLn "=================================================="
      mapM_ (\(nombre, f) -> printf "  %-26s %10.2f\n" nombre (f ls)) indicadores
      imprimirMapa "Ventas por categoria (S/):" (ventasPorCategoria ls)
      imprimirMapa "Unidades vendidas por categoria:" (unidadesPorCategoria ls)
      imprimirMapa "Cobros por metodo de pago (S/):" (pagosPorMetodo ps)
      imprimirMapa "Ventas por mozo (S/):" (ventasPorMozo ls)
      putStrLn "\nTop 5 productos de la carta (unidades):"
      mapM_ (\(p, q) -> printf "  %-22s %6.0f\n" p q) (topProductos 5 ls)
      putStrLn "\nPedidos con saldo pendiente (consumo - pagado):"
      let desc = pedidosDescuadrados ls ps
      if null desc then putStrLn "  ninguno"
      else mapM_ (\(p, d) -> printf "  %-6s saldo S/ %.2f\n" p d) desc
      putStrLn "\nCuadre del efectivo:"
      printf "  Apertura                  %10.2f\n" (tApertura t)
      printf "  (+) Ventas en efectivo    %10.2f\n" (buscar "Efectivo" (pagosPorMetodo ps))
      printf "  (-) Egresos de caja       %10.2f\n" (sum (map eMonto es))
      printf "  (=) Efectivo esperado     %10.2f\n" esperado
      printf "  Efectivo contado          %10.2f\n" (tContado t)
      putStrLn ("  Resultado: " ++ describir estado)

ventasCsv, pagosCsv, egresosCsv, turnoCsv :: [String]
ventasCsv =
  [ "pedido_id,hora,mozo,tipo,comprobante,doc_tipo,doc_num,cliente,producto,categoria,cantidad,precio_unit"
  , "P01,18:05,Carla,Mesa,Ticket,,,,Parrilla economica,Parrillas,2,25"
  , "P01,18:05,Carla,Mesa,Ticket,,,,Parrilla familiar,Parrillas,2,89"
  , "P01,18:05,Carla,Mesa,Ticket,,,,Ensalada fresca,Guarniciones,2,7"
  , "P02,18:20,Luis,Mesa,Ticket,,,,Parrilla familiar,Parrillas,1,89"
  , "P02,18:20,Luis,Mesa,Ticket,,,,Chilcano,Tragos,1,14"
  , "P03,18:35,Carla,Mesa,Boleta,DNI,59435350,Maria Lopez,Parrilla familiar,Parrillas,2,89"
  , "P03,18:35,Carla,Mesa,Boleta,DNI,59435350,Maria Lopez,Ensalada fresca,Guarniciones,3,7"
  , "P04,18:50,Luis,Mesa,Ticket,,,,Parrilla familiar,Parrillas,1,89"
  , "P04,18:50,Luis,Mesa,Ticket,,,,Tacu tacu con chuleta,Tacu tacu,2,28"
  , "P04,18:50,Luis,Mesa,Ticket,,,,Tallarin saltado,Pastas,2,26"
  , "P04,18:50,Luis,Mesa,Ticket,,,,Cerveza,Tragos,2,9"
  , "P04,18:50,Luis,Mesa,Ticket,,,,Agua mineral,Bebidas,1,3"
  , "P05,19:02,Carla,Llevar,Ticket,,,Lucia Mendoza,Piqueo caleta,Piqueos,4,45"
  , "P05,19:02,Carla,Llevar,Ticket,,,Lucia Mendoza,Parrilla familiar,Parrillas,1,89"
  , "P05,19:02,Carla,Llevar,Ticket,,,Lucia Mendoza,Inca Kola 1.5L,Bebidas,4,10"
  , "P05,19:02,Carla,Llevar,Ticket,,,Lucia Mendoza,Taper,Envases,5,1"
  , "P06,19:15,Luis,Delivery,Ticket,,,Carlos Ruiz,Aji de gallina,Criollo,2,22"
  , "P06,19:15,Luis,Delivery,Ticket,,,Carlos Ruiz,Piqueo caleta,Piqueos,1,45"
  , "P06,19:15,Luis,Delivery,Ticket,,,Carlos Ruiz,Agua mineral,Bebidas,2,3"
  , "P06,19:15,Luis,Delivery,Ticket,,,Carlos Ruiz,Taper,Envases,3,1"
  , "P07,19:28,Carla,Mesa,Factura,DNI,45678912,Pedro Diaz,Tallarin saltado,Pastas,2,26"
  , "P07,19:28,Carla,Mesa,Factura,DNI,45678912,Pedro Diaz,Parrilla economica,Parrillas,2,25"
  , "P07,19:28,Carla,Mesa,Factura,DNI,45678912,Pedro Diaz,Inca Kola 1.5L,Bebidas,3,10"
  , "P07,19:28,Carla,Mesa,Factura,DNI,45678912,Pedro Diaz,Ensalada fresca,Guarniciones,2,7"
  , "P08,19:40,Luis,Llevar,Ticket,,,Pedro Diaz,Tallarin saltado,Pastas,2,26"
  , "P08,19:40,Luis,Llevar,Ticket,,,Pedro Diaz,Parrilla familiar,Parrillas,1,89"
  , "P08,19:40,Luis,Llevar,Ticket,,,Pedro Diaz,Chilcano,Tragos,3,14"
  , "P08,19:40,Luis,Llevar,Ticket,,,Pedro Diaz,Agua mineral,Bebidas,1,3"
  , "P08,19:40,Luis,Llevar,Ticket,,,Pedro Diaz,Taper,Envases,3,1"
  , "P09,19:55,Carla,Delivery,Ticket,,,Maria Lopez,Tallarin saltado,Pastas,1,26"
  , "P09,19:55,Carla,Delivery,Ticket,,,Maria Lopez,Tacu tacu con lomo,Tacu tacu,1,32"
  , "P09,19:55,Carla,Delivery,Ticket,,,Maria Lopez,Inca Kola 1.5L,Bebidas,1,10"
  , "P09,19:55,Carla,Delivery,Ticket,,,Maria Lopez,Taper,Envases,2,1"
  , "P10,20:03,Luis,Mesa,Boleta,DNI,52236823,Lucia Mendoza,Parrilla economica,Parrillas,1,25"
  , "P10,20:03,Luis,Mesa,Boleta,DNI,52236823,Lucia Mendoza,Tallarin saltado,Pastas,2,26"
  , "P10,20:03,Luis,Mesa,Boleta,DNI,52236823,Lucia Mendoza,Inca Kola 1.5L,Bebidas,3,10"
  , "P10,20:03,Luis,Mesa,Boleta,DNI,52236823,Lucia Mendoza,Papas fritas,Guarniciones,2,8"
  , "P11,20:12,Carla,Llevar,Boleta,DNI,77532091,Maria Lopez,Tallarin saltado,Pastas,2,26"
  , "P11,20:12,Carla,Llevar,Boleta,DNI,77532091,Maria Lopez,Parrilla familiar,Parrillas,2,89"
  , "P11,20:12,Carla,Llevar,Boleta,DNI,77532091,Maria Lopez,Papas fritas,Guarniciones,1,8"
  , "P11,20:12,Carla,Llevar,Boleta,DNI,77532091,Maria Lopez,Ensalada fresca,Guarniciones,1,7"
  , "P11,20:12,Carla,Llevar,Boleta,DNI,77532091,Maria Lopez,Taper,Envases,4,1"
  , "P12,20:25,Luis,Mesa,Boleta,,,,Tacu tacu con lomo,Tacu tacu,1,32"
  , "P12,20:25,Luis,Mesa,Boleta,,,,Aji de gallina,Criollo,1,22"
  , "P12,20:25,Luis,Mesa,Boleta,,,,Parrilla familiar,Parrillas,1,89"
  , "P12,20:25,Luis,Mesa,Boleta,,,,Inca Kola 1.5L,Bebidas,3,10"
  , "P12,20:25,Luis,Mesa,Boleta,,,,Agua mineral,Bebidas,2,3"
  , "P13,20:37,Carla,Mesa,Ticket,,,,Piqueo caleta,Piqueos,4,45"
  , "P13,20:37,Carla,Mesa,Ticket,,,,Inca Kola 1.5L,Bebidas,1,10"
  , "P14,20:48,Luis,Llevar,Ticket,,,Ana Rojas,Parrilla economica,Parrillas,3,25"
  , "P14,20:48,Luis,Llevar,Ticket,,,Ana Rojas,Aji de gallina,Criollo,1,22"
  , "P14,20:48,Luis,Llevar,Ticket,,,Ana Rojas,Agua mineral,Bebidas,3,3"
  , "P14,20:48,Luis,Llevar,Ticket,,,Ana Rojas,Taper,Envases,4,1"
  , "P15,21:05,Carla,Mesa,Boleta,DNI,75741670,Carlos Ruiz,Tacu tacu con chuleta,Tacu tacu,4,28"
  , "P15,21:05,Carla,Mesa,Boleta,DNI,75741670,Carlos Ruiz,Pisco sour,Tragos,3,15"
  , "P15,21:05,Carla,Mesa,Boleta,DNI,75741670,Carlos Ruiz,Papas fritas,Guarniciones,1,8"
  , "P16,21:22,Luis,Mesa,Ticket,,,,Aji de gallina,Criollo,4,22"
  , "P16,21:22,Luis,Mesa,Ticket,,,,Parrilla familiar,Parrillas,1,89"
  , "P16,21:22,Luis,Mesa,Ticket,,,,Chicha morada jarra,Bebidas,2,12"
  , "P17,21:40,Carla,Mesa,Boleta,DNI,40128064,Kevin Alva,Aji de gallina,Criollo,1,22"
  , "P17,21:40,Carla,Mesa,Boleta,DNI,40128064,Kevin Alva,Parrilla familiar,Parrillas,2,89"
  , "P17,21:40,Carla,Mesa,Boleta,DNI,40128064,Kevin Alva,Tacu tacu con chuleta,Tacu tacu,2,28"
  , "P17,21:40,Carla,Mesa,Boleta,DNI,40128064,Kevin Alva,Chilcano,Tragos,3,14"
  , "P18,22:10,Luis,Delivery,Factura,RUC,10456789012,Mendoza Lucia,Parrilla familiar,Parrillas,1,89"
  , "P18,22:10,Luis,Delivery,Factura,RUC,10456789012,Mendoza Lucia,Tacu tacu con lomo,Tacu tacu,1,32"
  , "P18,22:10,Luis,Delivery,Factura,RUC,10456789012,Mendoza Lucia,Inca Kola 1.5L,Bebidas,3,10"
  , "P18,22:10,Luis,Delivery,Factura,RUC,10456789012,Mendoza Lucia,Taper,Envases,2,1"
  , "P19,22:35,Carla,Delivery,Ticket,,,,Aji de gallina,Criollo,1,22"
  , "P19,22:35,Carla,Delivery,Ticket,,,,Tacu tacu con lomo,Tacu tacu,1,32"
  , "P19,22:35,Carla,Delivery,Ticket,,,,Parrilla economica,Parrillas,1,25"
  , "P19,22:35,Carla,Delivery,Ticket,,,,Chilcano,Tragos,1,14"
  , "P19,22:35,Carla,Delivery,Ticket,,,,Taper,Envases,3,1"
  , "P20,23:05,Luis,Mesa,Ticket,,,,Tacu tacu con chuleta,Tacu tacu,2,28"
  , "P20,23:05,Luis,Mesa,Ticket,,,,Lomo saltado,Criollo,2,30"
  , "P20,23:05,Luis,Mesa,Ticket,,,,Papas fritas,Guarniciones,3,8"
  , "P21,23:40,Carla,Mesa,Ticket,,,,Tallarin saltado,Pastas,1,26"
  , "P21,23:40,Carla,Mesa,Ticket,,,,Tacu tacu con lomo,Tacu tacu,1,32"
  , "P21,23:40,Carla,Mesa,Ticket,,,,Piqueo caleta,Piqueos,1,45"
  , "P21,23:40,Carla,Mesa,Ticket,,,,Inca Kola 1.5L,Bebidas,1,10"
  , "P22,00:20,Luis,Llevar,Ticket,,,Rosa Quispe,Piqueo caleta,Piqueos,1,45"
  , "P22,00:20,Luis,Llevar,Ticket,,,Rosa Quispe,Parrilla economica,Parrillas,1,25"
  , "P22,00:20,Luis,Llevar,Ticket,,,Rosa Quispe,Agua mineral,Bebidas,1,3"
  , "P22,00:20,Luis,Llevar,Ticket,,,Rosa Quispe,Taper,Envases,2,1"
  , "P23,00:55,Carla,Mesa,Ticket,,,,Piqueo caleta,Piqueos,2,45"
  , "P23,00:55,Carla,Mesa,Ticket,,,,Agua mineral,Bebidas,2,3"
  , "P24,01:15,Luis,Delivery,Ticket,,,Pedro Diaz,Lomo saltado,Criollo,1,30"
  , "P24,01:15,Luis,Delivery,Ticket,,,Pedro Diaz,Piqueo caleta,Piqueos,1,45"
  , "P24,01:15,Luis,Delivery,Ticket,,,Pedro Diaz,Tallarin saltado,Pastas,1,26"
  , "P24,01:15,Luis,Delivery,Ticket,,,Pedro Diaz,Cerveza,Tragos,2,9"
  , "P24,01:15,Luis,Delivery,Ticket,,,Pedro Diaz,Ensalada fresca,Guarniciones,3,7"
  , "P24,01:15,Luis,Delivery,Ticket,,,Pedro Diaz,Taper,Envases,3,1"
  ]
pagosCsv =
  [ "pedido_id,metodo,monto"
  , "P01,Efectivo,242"
  , "P02,Efectivo,52"
  , "P02,YapePlin,51"
  , "P03,Tarjeta,199"
  , "P04,YapePlin,218"
  , "P05,Efectivo,314"
  , "P06,YapePlin,98"
  , "P07,Efectivo,146"
  , "P08,YapePlin,189"
  , "P09,YapePlin,70"
  , "P10,YapePlin,123"
  , "P11,Efectivo,249"
  , "P12,Tarjeta,179"
  , "P13,YapePlin,190"
  , "P14,Efectivo,110"
  , "P15,Efectivo,155"
  , "P16,Efectivo,201"
  , "P17,Efectivo,298"
  , "P18,YapePlin,153"
  , "P19,YapePlin,96"
  , "P20,Efectivo,140"
  , "P21,Efectivo,113"
  , "P22,YapePlin,75"
  , "P23,Tarjeta,96"
  , "P24,Efectivo,143"
  ]
egresosCsv =
  [ "egreso_id,monto,motivo,aprobado"
  , "E01,35,Compra de hielo,SI"
  , "E02,120,Pago gas balon,SI"
  , "E03,650,Adelanto a proveedor de carnes,NO"
  ]
turnoCsv =
  [ "turno_id,fecha,cajero,apertura,efectivo_contado"
  , "T-2026-11-28,2026-11-28,Milagros,200,1538"
  ]
