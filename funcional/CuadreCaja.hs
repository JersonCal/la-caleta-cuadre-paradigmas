module Main where

import qualified Data.Map.Strict as M
import Data.List (sortBy)
import Data.Ord (comparing, Down (..))
import System.Environment (getArgs)
import System.Directory (createDirectoryIfMissing)
import Text.Printf (printf)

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

convertir :: ([String] -> Maybe a) -> String -> [a]
convertir f texto = [x | Just x <- map f (filas texto)]

subtotal :: Linea -> Double
subtotal l = fromIntegral (lCantidad l) * lPrecio l

totalVentas :: [Linea] -> Double
totalVentas = sum . map subtotal

-- Es como una caja con cajones. Recibe una lista de cosas y dos funciones
agruparSuma :: Ord k => (a -> k) -> (a -> Double) -> [a] -> M.Map k Double
agruparSuma clave valor = foldr (\x acc -> M.insertWith (+) (clave x) (valor x) acc) M.empty

ventasPorCategoria, unidadesPorCategoria, ventasPorMozo, totalPorPedido :: [Linea] -> M.Map String Double
ventasPorCategoria   = agruparSuma lCategoria subtotal
unidadesPorCategoria = agruparSuma lCategoria (fromIntegral . lCantidad)
ventasPorMozo        = agruparSuma lMozo subtotal
totalPorPedido       = agruparSuma lPedido subtotal

pagosPorMetodo, pagadoPorPedido :: [Pago] -> M.Map String Double
pagosPorMetodo  = agruparSuma pMetodo pMonto
pagadoPorPedido = agruparSuma pPedido pMonto

filtrarPor :: (Linea -> String) -> String -> [Linea] -> [Linea]
filtrarPor campo valor = filter ((== valor) . campo)

topProductos :: Int -> [Linea] -> [(String, Double)]
topProductos n = take n . sortBy (comparing (Down . snd)) . M.toList
               . agruparSuma lProducto (fromIntegral . lCantidad)
               . filter ((/= "Envases") . lCategoria)

pedidosDescuadrados :: [Linea] -> [Pago] -> [(String, Double)]
pedidosDescuadrados ls ps =
  M.toList (M.filter (\d -> abs d > 0.005) saldos)
  where
    saldos = M.unionWith (+) (totalPorPedido ls) (M.map negate (pagadoPorPedido ps))

efectivoEsperado :: Turno -> [Pago] -> [Egreso] -> Double
efectivoEsperado t ps es = tApertura t + efectivoVentas - totalEgresos
  where
    efectivoVentas = M.findWithDefault 0 "Efectivo" (pagosPorMetodo ps)
    totalEgresos   = sum (map eMonto es)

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
  , ("Numero de pedidos",          fromIntegral . M.size . totalPorPedido)
  , ("Ticket promedio (S/)",       \ls -> totalVentas ls / max 1 (fromIntegral (M.size (totalPorPedido ls))))
  , ("Ventas en mesa (S/)",        totalVentas . filtrarPor lTipo "Mesa")
  , ("Ventas para llevar (S/)",    totalVentas . filtrarPor lTipo "Llevar")
  , ("Ventas por delivery (S/)",   totalVentas . filtrarPor lTipo "Delivery")
  ]

imprimirMapa :: String -> M.Map String Double -> IO ()
imprimirMapa titulo m = do
  putStrLn ("\n" ++ titulo)
  mapM_ (\(k, v) -> printf "  %-22s %10.2f\n" k v) (sortBy (comparing (Down . snd)) (M.toList m))

main :: IO ()
main = do
  args <- getArgs
  let dir = case args of { (d : _) -> d; [] -> "data" }
  ls <- convertir aLinea  <$> readFile (dir ++ "/ventas.csv")
  ps <- convertir aPago   <$> readFile (dir ++ "/pagos.csv")
  es <- convertir aEgreso <$> readFile (dir ++ "/egresos.csv")
  ts <- convertir aTurno  <$> readFile (dir ++ "/turno.csv")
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
      printf "  (+) Ventas en efectivo    %10.2f\n" (M.findWithDefault 0 "Efectivo" (pagosPorMetodo ps))
      printf "  (-) Egresos de caja       %10.2f\n" (sum (map eMonto es))
      printf "  (=) Efectivo esperado     %10.2f\n" esperado
      printf "  Efectivo contado          %10.2f\n" (tContado t)
      putStrLn ("  Resultado: " ++ describir estado)
      createDirectoryIfMissing True "salidas"
      writeFile "salidas/cuadre_funcional.csv" $ unlines $
        "clave,valor"
        : [ "total_vendido," ++ show (totalVentas ls)
          , "efectivo_esperado," ++ show esperado
          , "efectivo_contado," ++ show (tContado t)
          , "diferencia," ++ show (diferencia estado)
          ]
        ++ [ "metodo_" ++ k ++ "," ++ show v | (k, v) <- M.toList (pagosPorMetodo ps) ]
      putStrLn "\n>> Archivo generado: salidas/cuadre_funcional.csv"
