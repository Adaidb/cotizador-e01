# Taller 6 · Unificación paso a paso

Número de control: 22100181
Equipo: 01

## Paso 2 · Trazar a mano

| # | ¿Unifican? | Ligaduras, o la regla que lo impide |
|---|---|---|
| 1 | Sí | `Id = 'EMB-1'`, `P = 5000`, `T = general` |
| 2 | No | Regla 3: mismo nombre (`cotizacion`), pero distinto número de argumentos (2 contra 3). |
| 3 | Sí | `X = a`, `R = [b, c]` |
| 4 | No | Regla 3 y 4: `[X, Y]` es una lista de exactamente 2 elementos y `[a, b, c]` tiene 3. |
| 5 | Sí | `Colombia = colombia`  |
| 6 | No | Regla 2 y 3: `X` se liga a `a` en el primer argumento; en el segundo `X` ya vale `a` y no unifica con `b`. |
| 7 | Sí | `X = a`, `Y = a` (en el primer argumento `X = Y`, y en el segundo `Y = a` propaga el valor a ambas). |
| 8 | Sí | `Id = 'EMB-2'`, `T = 950150`  |
| 9 | No | Regla 2 y 3: en el primer argumento de `cotizacion`, `T` se liga a `1`; en el segundo, `T`  no unifica con `2`. |
| 10 | No | Regla 4: `[C \| R]` exige al menos un elemento cabeza y una cola, mientras que `[]` es la lista vacía. |

## Paso 4 · El trazo

`?- aplica_descuento(8000, descuento(8000, 5, mas_de)).`

Primera cláusula que intenta: `aplica_descuento(PesoKg, descuento(UmbralKg, _, a_partir_de)) :- PesoKg >= UmbralKg.`

Qué pasa en su cabeza: Intenta unificar argumento por argumento. `PesoKg` se liga a `8000` y `UmbralKg` se liga a `8000`, pero al llegar al tercer argumento de `descuento/3`, el átomo `a_partir_de` no unifica con el átomo `mas_de` (Regla 1: una constante solo unifica consigo misma). La unificación de la cabeza falla de inmediato, se deshacen las ligaduras y Prolog no evalúa el cuerpo.

Segunda cláusula: `aplica_descuento(PesoKg, descuento(UmbralKg, _, mas_de)) :- PesoKg > UmbralKg.`

Qué pasa en su cabeza y en su cuerpo: En la cabeza unifican todos los argumentos: `PesoKg = 8000`, `UmbralKg = 8000`, el segundo argumento `5` unifica con la variable anónima `_`, y la constante `mas_de` unifica consigo misma. Luego pasa al cuerpo y evalúa `8000 > 8000`; como `8000` no es estrictamente mayor que `8000`, la comparación aritmética falla.

Respuesta final de Prolog: `false.`