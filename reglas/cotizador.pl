:- consult(variante).

% cotizar(+Embarque, -Resultado)
cotizar(E, error(Id, Motivo)) :-
    E = embarque(Id, _, _, _, _, _, _),
    once(rechazo(E, Motivo)), !.
cotizar(E, ok(Id, C)) :-
    E = embarque(Id, _, _, _, _, _, _),
    \+ rechazo(E, _),
    calcular(E, C).

% rechazo(+Embarque, -Motivo): una clausula por motivo, en orden
rechazo(embarque(_, Peso, _, _, _, _, _), peso_invalido) :-
    Peso =< 0.
rechazo(embarque(_, _, Dist, _, _, _, _), distancia_invalida) :-
    Dist =< 0.
rechazo(embarque(_, _, _, Tipo, _, _, _), tipo_desconocido) :-
    \+ recargo(Tipo, _, _).
rechazo(embarque(_, _, _, _, Puente, _, _), puente_desconocido) :-
    \+ cuota_puente(Puente, _).
rechazo(embarque(_, _, _, peligrosa, _, none, _), falta_numero_un).
rechazo(embarque(_, _, _, sobredimensionada, _, _, none), falta_permiso).
rechazo(embarque(_, Peso, _, Tipo, _, _, _), excede_peso_maximo) :-
    Tipo \== sobredimensionada,
    peso_maximo(Max),
    Peso > Max.

% pct(+Monto, +Porcentaje, -Resultado): redondeo entero
pct(Monto, P, R) :-
    R is (Monto * P + 50) // 100.

% aplica_descuento(+Peso): segun criterio de variante.pl
aplica_descuento(Peso) :-
    descuento(Umbral, _, a_partir_de),
    Peso >= Umbral.
aplica_descuento(Peso) :-
    descuento(Umbral, _, mas_de),
    Peso > Umbral.

% monto_descuento(+Peso, +Bruto, -Desc)
monto_descuento(Peso, Bruto, D) :-
    aplica_descuento(Peso), !,
    descuento(_, P, _),
    pct(Bruto, P, D).
monto_descuento(_, _, 0).

% base_monto(+Flete, +Cuota, -Base): dos clausulas segun base_recargo/1
base_monto(Flete, _, Flete) :-
    base_recargo(flete), !.
base_monto(Flete, Cuota, Base) :-
    base_recargo(subtotal),
    Base is Flete + Cuota.

% monto_recargo(+Tipo, +Flete, +Cuota, -Recargo)
monto_recargo(Tipo, Flete, Cuota, Rec) :-
    recargo(Tipo, Pct, Fija),
    base_monto(Flete, Cuota, Base),
    pct(Base, Pct, Variable),
    Rec is Variable + Fija.

% calcular(+Embarque, -Cotizacion)
calcular(embarque(_, Peso, Dist, Tipo, Puente, _, _),
         cotizacion(Bruto, Desc, Flete, Cuota, Rec, Ajuste, Total)) :-
    tarifa_km(Tarifa),
    Bruto is Dist * Tarifa,
    monto_descuento(Peso, Bruto, Desc),
    Flete is Bruto - Desc,
    cuota_puente(Puente, Cuota),
    monto_recargo(Tipo, Flete, Cuota, Rec),
    Calc is Flete + Cuota + Rec,
    minimo(Min),
    Total is max(Calc, Min),
    Ajuste is Total - Calc.

% resumen(+Embarques, -Resumen)
resumen(Embarques, resumen(Cotizados, Rechazados, Total, PorPuente)) :-
    maplist(cotizar, Embarques, Resultados),
    cotizados(Resultados, Cotizados),
    rechazados(Resultados, Rechazados),
    total(Resultados, Total),
    findall(P-S, (cuota_puente(P, _), suma_puente(Embarques, Resultados, P, S)), PorPuente).

% cotizados(+Resultados, -Cantidad)
cotizados([], 0).
cotizados([ok(_, _) | R], N) :-
    cotizados(R, N0),
    N is N0 + 1.
cotizados([error(_, _) | R], N) :-
    cotizados(R, N).

% rechazados(+Resultados, -ListaIdMotivo)
rechazados([], []).
rechazados([ok(_, _) | R], L) :-
    rechazados(R, L).
rechazados([error(Id, Motivo) | R], [Id-Motivo | L]) :-
    rechazados(R, L).

% total(+Resultados, -SumaTotales)
total([], 0).
total([ok(_, cotizacion(_, _, _, _, _, _, T)) | R], S) :-
    total(R, S0),
    S is S0 + T.
total([error(_, _) | R], S) :-
    total(R, S).

% suma_puente(+Embarques, +Resultados, +Puente, -Suma)
suma_puente([], [], _, 0).
suma_puente([embarque(_, _, _, _, Puente, _, _) | Es],
            [ok(_, cotizacion(_, _, _, _, _, _, T)) | Rs],
            Puente, S) :- !,
    suma_puente(Es, Rs, Puente, S0),
    S is S0 + T.
suma_puente([_ | Es], [_ | Rs], Puente, S) :-
    suma_puente(Es, Rs, Puente, S).