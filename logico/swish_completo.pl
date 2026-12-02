% Archivo para pegar completo en https://swish.swi-prolog.org

turno('T-2026-11-28', 'Milagros', 200, 1538).

% pedido(Id, Tipo, Comprobante, TipoDoc, NumDoc, Cliente).
pedido(p01, mesa, ticket, ninguno, ninguno, ninguno).
pedido(p02, mesa, ticket, ninguno, ninguno, ninguno).
pedido(p03, mesa, boleta, dni, '59435350', 'Maria Lopez').
pedido(p04, mesa, ticket, ninguno, ninguno, ninguno).
pedido(p05, llevar, ticket, ninguno, ninguno, 'Lucia Mendoza').
pedido(p06, delivery, ticket, ninguno, ninguno, 'Carlos Ruiz').
pedido(p07, mesa, factura, dni, '45678912', 'Pedro Diaz').
pedido(p08, llevar, ticket, ninguno, ninguno, 'Pedro Diaz').
pedido(p09, delivery, ticket, ninguno, ninguno, 'Maria Lopez').
pedido(p10, mesa, boleta, dni, '52236823', 'Lucia Mendoza').
pedido(p11, llevar, boleta, dni, '77532091', 'Maria Lopez').
pedido(p12, mesa, boleta, ninguno, ninguno, ninguno).
pedido(p13, mesa, ticket, ninguno, ninguno, ninguno).
pedido(p14, llevar, ticket, ninguno, ninguno, 'Ana Rojas').
pedido(p15, mesa, boleta, dni, '75741670', 'Carlos Ruiz').
pedido(p16, mesa, ticket, ninguno, ninguno, ninguno).
pedido(p17, mesa, boleta, dni, '40128064', 'Kevin Alva').
pedido(p18, delivery, factura, ruc, '10456789012', 'Mendoza Lucia').
pedido(p19, delivery, ticket, ninguno, ninguno, ninguno).
pedido(p20, mesa, ticket, ninguno, ninguno, ninguno).
pedido(p21, mesa, ticket, ninguno, ninguno, ninguno).
pedido(p22, llevar, ticket, ninguno, ninguno, 'Rosa Quispe').
pedido(p23, mesa, ticket, ninguno, ninguno, ninguno).
pedido(p24, delivery, ticket, ninguno, ninguno, 'Pedro Diaz').

% linea(Pedido, Producto, Categoria, Cantidad, PrecioUnit).
linea(p01, 'Parrilla economica', 'Parrillas', 2, 25).
linea(p01, 'Parrilla familiar', 'Parrillas', 2, 89).
linea(p01, 'Ensalada fresca', 'Guarniciones', 2, 7).
linea(p02, 'Parrilla familiar', 'Parrillas', 1, 89).
linea(p02, 'Chilcano', 'Tragos', 1, 14).
linea(p03, 'Parrilla familiar', 'Parrillas', 2, 89).
linea(p03, 'Ensalada fresca', 'Guarniciones', 3, 7).
linea(p04, 'Parrilla familiar', 'Parrillas', 1, 89).
linea(p04, 'Tacu tacu con chuleta', 'Tacu tacu', 2, 28).
linea(p04, 'Tallarin saltado', 'Pastas', 2, 26).
linea(p04, 'Cerveza', 'Tragos', 2, 9).
linea(p04, 'Agua mineral', 'Bebidas', 1, 3).
linea(p05, 'Piqueo caleta', 'Piqueos', 4, 45).
linea(p05, 'Parrilla familiar', 'Parrillas', 1, 89).
linea(p05, 'Inca Kola 1.5L', 'Bebidas', 4, 10).
linea(p05, 'Taper', 'Envases', 5, 1).
linea(p06, 'Aji de gallina', 'Criollo', 2, 22).
linea(p06, 'Piqueo caleta', 'Piqueos', 1, 45).
linea(p06, 'Agua mineral', 'Bebidas', 2, 3).
linea(p06, 'Taper', 'Envases', 3, 1).
linea(p07, 'Tallarin saltado', 'Pastas', 2, 26).
linea(p07, 'Parrilla economica', 'Parrillas', 2, 25).
linea(p07, 'Inca Kola 1.5L', 'Bebidas', 3, 10).
linea(p07, 'Ensalada fresca', 'Guarniciones', 2, 7).
linea(p08, 'Tallarin saltado', 'Pastas', 2, 26).
linea(p08, 'Parrilla familiar', 'Parrillas', 1, 89).
linea(p08, 'Chilcano', 'Tragos', 3, 14).
linea(p08, 'Agua mineral', 'Bebidas', 1, 3).
linea(p08, 'Taper', 'Envases', 3, 1).
linea(p09, 'Tallarin saltado', 'Pastas', 1, 26).
linea(p09, 'Tacu tacu con lomo', 'Tacu tacu', 1, 32).
linea(p09, 'Inca Kola 1.5L', 'Bebidas', 1, 10).
linea(p09, 'Taper', 'Envases', 2, 1).
linea(p10, 'Parrilla economica', 'Parrillas', 1, 25).
linea(p10, 'Tallarin saltado', 'Pastas', 2, 26).
linea(p10, 'Inca Kola 1.5L', 'Bebidas', 3, 10).
linea(p10, 'Papas fritas', 'Guarniciones', 2, 8).
linea(p11, 'Tallarin saltado', 'Pastas', 2, 26).
linea(p11, 'Parrilla familiar', 'Parrillas', 2, 89).
linea(p11, 'Papas fritas', 'Guarniciones', 1, 8).
linea(p11, 'Ensalada fresca', 'Guarniciones', 1, 7).
linea(p11, 'Taper', 'Envases', 4, 1).
linea(p12, 'Tacu tacu con lomo', 'Tacu tacu', 1, 32).
linea(p12, 'Aji de gallina', 'Criollo', 1, 22).
linea(p12, 'Parrilla familiar', 'Parrillas', 1, 89).
linea(p12, 'Inca Kola 1.5L', 'Bebidas', 3, 10).
linea(p12, 'Agua mineral', 'Bebidas', 2, 3).
linea(p13, 'Piqueo caleta', 'Piqueos', 4, 45).
linea(p13, 'Inca Kola 1.5L', 'Bebidas', 1, 10).
linea(p14, 'Parrilla economica', 'Parrillas', 3, 25).
linea(p14, 'Aji de gallina', 'Criollo', 1, 22).
linea(p14, 'Agua mineral', 'Bebidas', 3, 3).
linea(p14, 'Taper', 'Envases', 4, 1).
linea(p15, 'Tacu tacu con chuleta', 'Tacu tacu', 4, 28).
linea(p15, 'Pisco sour', 'Tragos', 3, 15).
linea(p15, 'Papas fritas', 'Guarniciones', 1, 8).
linea(p16, 'Aji de gallina', 'Criollo', 4, 22).
linea(p16, 'Parrilla familiar', 'Parrillas', 1, 89).
linea(p16, 'Chicha morada jarra', 'Bebidas', 2, 12).
linea(p17, 'Aji de gallina', 'Criollo', 1, 22).
linea(p17, 'Parrilla familiar', 'Parrillas', 2, 89).
linea(p17, 'Tacu tacu con chuleta', 'Tacu tacu', 2, 28).
linea(p17, 'Chilcano', 'Tragos', 3, 14).
linea(p18, 'Parrilla familiar', 'Parrillas', 1, 89).
linea(p18, 'Tacu tacu con lomo', 'Tacu tacu', 1, 32).
linea(p18, 'Inca Kola 1.5L', 'Bebidas', 3, 10).
linea(p18, 'Taper', 'Envases', 2, 1).
linea(p19, 'Aji de gallina', 'Criollo', 1, 22).
linea(p19, 'Tacu tacu con lomo', 'Tacu tacu', 1, 32).
linea(p19, 'Parrilla economica', 'Parrillas', 1, 25).
linea(p19, 'Chilcano', 'Tragos', 1, 14).
linea(p19, 'Taper', 'Envases', 3, 1).
linea(p20, 'Tacu tacu con chuleta', 'Tacu tacu', 2, 28).
linea(p20, 'Lomo saltado', 'Criollo', 2, 30).
linea(p20, 'Papas fritas', 'Guarniciones', 3, 8).
linea(p21, 'Tallarin saltado', 'Pastas', 1, 26).
linea(p21, 'Tacu tacu con lomo', 'Tacu tacu', 1, 32).
linea(p21, 'Piqueo caleta', 'Piqueos', 1, 45).
linea(p21, 'Inca Kola 1.5L', 'Bebidas', 1, 10).
linea(p22, 'Piqueo caleta', 'Piqueos', 1, 45).
linea(p22, 'Parrilla economica', 'Parrillas', 1, 25).
linea(p22, 'Agua mineral', 'Bebidas', 1, 3).
linea(p22, 'Taper', 'Envases', 2, 1).
linea(p23, 'Piqueo caleta', 'Piqueos', 2, 45).
linea(p23, 'Agua mineral', 'Bebidas', 2, 3).
linea(p24, 'Lomo saltado', 'Criollo', 1, 30).
linea(p24, 'Piqueo caleta', 'Piqueos', 1, 45).
linea(p24, 'Tallarin saltado', 'Pastas', 1, 26).
linea(p24, 'Cerveza', 'Tragos', 2, 9).
linea(p24, 'Ensalada fresca', 'Guarniciones', 3, 7).
linea(p24, 'Taper', 'Envases', 3, 1).

% pago(Pedido, Metodo, Monto).
pago(p01, efectivo, 242).
pago(p02, efectivo, 52).
pago(p02, yapeplin, 51).
pago(p03, tarjeta, 199).
pago(p04, yapeplin, 218).
pago(p05, efectivo, 314).
pago(p06, yapeplin, 98).
pago(p07, efectivo, 146).
pago(p08, yapeplin, 189).
pago(p09, yapeplin, 70).
pago(p10, yapeplin, 123).
pago(p11, efectivo, 249).
pago(p12, tarjeta, 179).
pago(p13, yapeplin, 190).
pago(p14, efectivo, 110).
pago(p15, efectivo, 155).
pago(p16, efectivo, 201).
pago(p17, efectivo, 298).
pago(p18, yapeplin, 153).
pago(p19, yapeplin, 96).
pago(p20, efectivo, 140).
pago(p21, efectivo, 113).
pago(p22, yapeplin, 75).
pago(p23, tarjeta, 96).
pago(p24, efectivo, 143).

% egreso(Id, Monto, Motivo, Aprobado).
egreso(e01, 35, 'Compra de hielo', si).
egreso(e02, 120, 'Pago gas balon', si).
egreso(e03, 650, 'Adelanto a proveedor de carnes', no).


limite_aprobacion(500).
tolerancia(0.01).

requiere_nombre(llevar).
requiere_nombre(delivery).

semaforo(cuadra, verde).
semaforo(falta,  rojo).
semaforo(sobra,  naranja).

suma([], 0).
suma([X|Xs], S) :- suma(Xs, S1), S is S1 + X.

contar([], 0).
contar([_|Xs], N) :- contar(Xs, N1), N is N1 + 1.

total_pedido(P, Total) :-
    pedido(P, _, _, _, _, _),
    findall(S, (linea(P, _, _, Cant, Precio), S is Cant * Precio), Subtotales),
    suma(Subtotales, Total).

pagado(P, Total) :-
    pedido(P, _, _, _, _, _),
    findall(M, pago(P, _, M), Montos),
    suma(Montos, Total).

cobrado_por_metodo(Metodo, Total) :-
    member(Metodo, [efectivo, tarjeta, yapeplin]),
    findall(M, pago(_, Metodo, M), L),
    suma(L, Total).

total_egresos(T) :- findall(M, egreso(_, M, _, _), L), suma(L, T).

efectivo_esperado(Esperado) :-
    turno(_, _, Apertura, _),
    cobrado_por_metodo(efectivo, Efectivo),
    total_egresos(Egresos),
    Esperado is Apertura + Efectivo - Egresos.

clasificar(D, cuadra) :- tolerancia(T), abs(D) < T, !.
clasificar(D, falta)  :- D < 0, !.
clasificar(_, sobra).

estado_caja(Estado, Diferencia) :-
    efectivo_esperado(Esperado),
    turno(_, _, _, Contado),
    Diferencia is Contado - Esperado,
    clasificar(Diferencia, Estado).

solo_digitos(Atomo) :- atom_chars(Atomo, Cs), Cs \== [], forall(member(C, Cs), char_type(C, digit(_))).

doc_valido(dni, Num) :- atom_length(Num, 8), solo_digitos(Num).
doc_valido(ruc, Num) :-
    atom_length(Num, 11), solo_digitos(Num),
    sub_atom(Num, 0, 2, _, Prefijo),
    member(Prefijo, ['10', '20']).

comprobante_valido(P) :- pedido(P, _, ticket, _, _, _).
comprobante_valido(P) :-
    pedido(P, _, boleta, TipoDoc, Num, Cliente),
    member(TipoDoc, [dni, ruc]), doc_valido(TipoDoc, Num),
    Cliente \== ninguno.
comprobante_valido(P) :-
    pedido(P, _, factura, ruc, Num, Cliente),
    doc_valido(ruc, Num),
    Cliente \== ninguno.

alerta(comprobante_invalido(P, Tipo)) :-
    pedido(P, _, Tipo, _, _, _),
    \+ comprobante_valido(P).

alerta(falta_nombre_cliente(P, Tipo)) :-
    pedido(P, Tipo, _, _, _, ninguno),
    requiere_nombre(Tipo).

alerta(pago_incompleto(P, Falta)) :-
    total_pedido(P, Total), pagado(P, Pagado),
    Falta is Total - Pagado, tolerancia(T), Falta > T.

alerta(pago_excedido(P, Exceso)) :-
    total_pedido(P, Total), pagado(P, Pagado),
    Exceso is Pagado - Total, tolerancia(T), Exceso > T.

alerta(egreso_sin_aprobacion(E, Monto)) :-
    egreso(E, Monto, _, no),
    limite_aprobacion(L), Monto > L.

alerta(descuadre_caja(Estado, Diferencia)) :-
    estado_caja(Estado, Diferencia),
    Estado \== cuadra.

puede_cerrar_turno :- \+ alerta(_).

pedidos_de_tipo(Tipo, Lista) :- findall(P, pedido(P, Tipo, _, _, _, _), Lista).
pedido_mayor(P, Total) :-
    total_pedido(P, Total),
    \+ (total_pedido(_, Otro), Otro > Total).

reporte :-
    turno(Id, Cajero, Apertura, Contado),
    efectivo_esperado(Esperado),
    estado_caja(Estado, Dif), semaforo(Estado, Color),
    format("==================================================~n"),
    format(" AUDITORIA DEL TURNO - PARADIGMA LOGICO (Prolog)~n"),
    format(" Turno: ~w   Cajero(a): ~w~n", [Id, Cajero]),
    format("==================================================~n"),
    format("  Apertura            ~2f~n", [Apertura]),
    format("  Efectivo esperado   ~2f~n", [Esperado]),
    format("  Efectivo contado    ~2f~n", [Contado]),
    format("  Estado de caja      ~w (~w), diferencia ~2f~n~n", [Estado, Color, Dif]),
    findall(A, alerta(A), Alertas),
    contar(Alertas, N),
    format("Alertas encontradas: ~w~n", [N]),
    forall(member(A, Alertas), format("  - ~w~n", [A])),
    (   puede_cerrar_turno
    ->  format("~nResultado: el turno PUEDE cerrarse.~n")
    ;   format("~nResultado: el turno NO puede cerrarse hasta resolver las alertas.~n")
    ).

alertas_csv :-
    forall(alerta(A),
           ( A =.. [Tipo | Args],
             atomic_list_concat(Args, ' ', Detalle),
             format("~w;~w~n", [Tipo, Detalle]) )).
