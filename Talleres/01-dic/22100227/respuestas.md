## no.control: 22100227
## tres enfoques

| Enfoque | Idea principal | Ventaja clave | Desventaja clave |
| --- | --- | --- | --- |
| **Funciones puras con datos inmutables** | Transformar mapas/objetos mediante funciones sin mutar estado ni depender de efectos externos. | Trazabilidad total, pruebas unitarias directas y ausencia de efectos colaterales. | Agregar muchas variantes puede requerir tocar funciones o cadenas de composición. |
| **Reglas declarativas** | Definir tarifas, porcentajes, criterios y políticas en estructuras de datos o mapas de configuración. | Fácil de auditar, parametrizar y extender sin reescribir la lógica central. | Reglas complejas con condiciones compuestas pueden volverse difíciles de leer en datos. |
| **Procesos concurrentes** | Repartir el trabajo entre procesos ligeros y recolectar resultados. | Aprovecha múltiples núcleos en lotes grandes independientes. | Reordena respuestas si no se preserva el índice o el orden al reunirlas. |

---

## Escenario 1: Agregar un recargo

**Reglas declarativas** (combinadas con funciones puras para aplicar el cálculo).

### Justificación

En el cotizador, un recargo depende de parámetros configurables como porcentaje (`pct`), cuota fija (`fija`), tipo de carga y base de cálculo (`:flete` o `:subtotal`). Expresar estos valores en estructuras declarativas permite ajustar tarifas o incorporar un nuevo recargo configurando datos en lugar de multiplicar ramas condicionales dentro de la función de cálculo.

### Limitación

Cuando un recargo exige lógica condicional no trivial (por ejemplo, reglas escalonadas por tramo horario, combinación de múltiples restricciones o validaciones especiales), un simple mapa declarativo se queda corto y obliga a respaldarlo con funciones específicas o guardas.

### Ejemplo breve del repositorio

En `Cotizador` (Elixir), la regla se consulta de forma declarativa desde `reglas.recargo` y se resuelve la base mediante coincidencia de patrones:

```elixir
recargo_reglas = Map.fetch!(reglas.recargo, embarque.tipo)
base_calc = base_recargo(reglas.base_recargo, flete, cuota_puente)
recargo = pct(base_calc, recargo_reglas.pct) + recargo_reglas.fija

```

---

## Escenario 2: Procesar mil embarques conservando el orden de los rechazos

**Funciones puras con datos inmutables** 

### Justificación

Cotizar mil embarques en memoria es una operación rápida y sin efectos externos. Con `Enum.map` y `Enum.reduce` sobre datos inmutables se garantiza determinismo, se acumulan en un solo recorrido los cotizados, los totales por puente y los rechazos `{embarque.id, motivo}`, y al final `Enum.reverse/1` restituye exactamente el orden original en que llegaron los rechazos.

### Limitación

Al ejecutarse de forma secuencial en un único flujo sobre toda la lista, no reparte el cómputo entre varios núcleos si en el futuro `cotizar/2` se vuelve costoso o realiza operaciones lentas.

### Ejemplo breve del repositorio

En `Cotizador.resumen/2` (Elixir), se transforman los embarques, se acumulan los rechazos anteponiendo cada tupla en `acc.rechazados` y se invierte al final para conservar el orden de entrada:

```elixir
embarques
|> Enum.map(fn embarque -> {embarque, cotizar(embarque, reglas)} end)
|> Enum.reduce(
  %{cotizados: 0, rechazados: [], total: 0, por_puente: %{comercio_mundial: 0, colombia: 0}},
  fn
    {embarque, {:ok, cotizacion}}, acc ->
      %{acc | cotizados: acc.cotizados + 1, total: acc.total + cotizacion.total}

    {embarque, {:error, motivo}}, acc ->
      %{acc | rechazados: [{embarque.id, motivo} | acc.rechazados]}
  end
)
|> update_in([:rechazados], &Enum.reverse/1)

```

