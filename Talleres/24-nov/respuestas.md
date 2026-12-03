# Taller 8: Actualización perdida

**Control:** 22100181  
**Commit de la prueba que falla:** `75495b5e12d868ec588974dfb8cb9f0cf1faad4f`

## 1. Escenario de actualización perdida

En la versión inicial con ETS (`Cotizador.Contador`), `incrementar/2` no es atómica porque lee el valor actual con `total/1` y después escribe `actual + 1` con `:ets.insert/2`. Cuando dos procesos se intercalan:

```text
Estado inicial: total = 0

Proceso A                       Proceso B
---------                       ---------
lee total (0)
                                lee total (0)
ejecuta despues_de_leer.()
escribe 0 + 1 = 1
                                ejecuta despues_de_leer.()
                                escribe 0 + 1 = 1  <-- sobrescribe el 1 de A

Resultado final: total = 1 (se perdió 1 incremento; se esperaba 2)