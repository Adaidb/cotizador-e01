# Taller 6 · Unificación paso a paso

Número de control: 22100227
Equipo: 1

## Paso 2 · Trazar a mano

| # | ¿Unifican? | Ligaduras, o la regla que lo impide |
|---|---|---|
| 1 | Sí | `Id = 'EMB-1'`, `P = 5000`, `T = general` |
| 2 | No | Regla 3: mismo nombre (`cotizacion`), pero distinta aridad (2 argumentos contra 3) |
| 3 | Sí | `X = a`, `R = [b, c]` |
| 4 | No | Regla 3 y 4: `[X, Y]` es una lista de exactamente 2 elementos; `[a, b, c]` tiene 3 |
| 5 | Sí | `Colombia = colombia` (`colombia` es constante y `Colombia` es variable) |
| 6 | No | Regla 1 y 2: `X` se liga a `a` en el primer argumento; en el segundo `X` ya vale `a` y `a` no unifica con `b` |
| 7 | Sí | `X = a`, `Y = a` (primero `X = Y`, luego `Y = a`) |
| 8 | Sí | `Id = 'EMB-2'`, `T = 950150` (el `_` unifica con `950150` sin guardar ligadura) |
| 9 | No | Regla 1 y 2: `T` se liga a `1` en el primer argumento de `cotizacion`; luego `T` (que vale `1`) no unifica con `2` |
| 10 | No | Regla 4: `[C \| R]` requiere al menos un elemento; `[]` es la lista vacía y no tiene ninguno |

## Paso 4 · El trazo

`?- aplica_descuento(8000, descuento(8000, 5, mas_de)).`

Primera cláusula que intenta: `aplica_descuento(Peso, descuento(Umbral, _, a_partir_de)) :- Peso >= Umbral.`

Qué pasa en su cabeza: Falla la unificación porque el tercer argumento de `descuento` en la consulta es el átomo `mas_de` y en la cabeza es `a_partir_de` (constantes distintas, regla 1). No llega a evaluar el cuerpo.

Segunda cláusula: `aplica_descuento(Peso, descuento(Umbral, _, mas_de)) :- Peso > Umbral.`

Qué pasa en su cabeza y en su cuerpo: La cabeza unifica con éxito (`Peso = 8000`, `Umbral = 8000`, `_ = 5`, `mas_de = mas_de`). Pasa al cuerpo y evalúa `8000 > 8000`, lo cual es falso.

Respuesta final de Prolog: `false.`