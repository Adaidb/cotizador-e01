defmodule Cotizador do
  @tipos [:general, :refrigerada, :peligrosa, :sobredimensionada]

  def cotizar(embarque, reglas) do
    with :ok <- validar(embarque, reglas) do
      {:ok, calcular(embarque, reglas)}
    end
  end

  defp validar(%{peso_kg: peso}, _reglas) when peso <= 0,
    do: {:error, :peso_invalido}

  defp validar(%{distancia_km: distancia}, _reglas) when distancia <= 0,
    do: {:error, :distancia_invalida}

  defp validar(%{tipo: tipo}, _reglas) when tipo not in @tipos,
    do: {:error, :tipo_desconocido}

  defp validar(%{puente: puente}, reglas)
       when not is_map_key(reglas.cuota_puente, puente),
       do: {:error, :puente_desconocido}

  defp validar(%{tipo: :peligrosa, numero_un: nil}, _reglas),
    do: {:error, :falta_numero_un}

  defp validar(%{tipo: :sobredimensionada, permiso: permiso}, _reglas)
       when permiso in [nil, false],
       do: {:error, :falta_permiso}

  defp validar(%{tipo: :sobredimensionada}, _reglas), do: :ok

  defp validar(%{peso_kg: peso}, reglas) when peso > reglas.peso_maximo_kg,
    do: {:error, :excede_peso_maximo}

  defp validar(_embarque, _reglas), do: :ok

  defp calcular(embarque, reglas) do
    flete_bruto = embarque.distancia_km * reglas.tarifa_km
    descuento = calcular_descuento(embarque.peso_kg, reglas.descuento, flete_bruto)
    flete = flete_bruto - descuento
    cuota_puente = Map.fetch!(reglas.cuota_puente, embarque.puente)

    recargo_reglas = Map.fetch!(reglas.recargo, embarque.tipo)
    base_calculo = base_recargo(reglas.base_recargo, flete, cuota_puente)
    recargo = pct(base_calculo, recargo_reglas.pct) + recargo_reglas.fija

    subtotal = flete + cuota_puente + recargo
    total = max(subtotal, reglas.minimo)

    %{
      flete_bruto: flete_bruto,
      descuento: descuento,
      flete: flete,
      cuota_puente: cuota_puente,
      recargo: recargo,
      ajuste_minimo: total - subtotal,
      total: total
    }
  end

  defp base_recargo(:subtotal, flete, cuota_puente), do: flete + cuota_puente
  defp base_recargo(:flete, flete, _cuota_puente), do: flete

  defp calcular_descuento(
         peso,
         %{criterio: :a_partir_de, umbral_kg: umbral, pct: porcentaje},
         flete_bruto
       )
       when peso >= umbral do
    pct(flete_bruto, porcentaje)
  end

  defp calcular_descuento(
         peso,
         %{criterio: :mas_de, umbral_kg: umbral, pct: porcentaje},
         flete_bruto
       )
       when peso > umbral do
    pct(flete_bruto, porcentaje)
  end

  defp calcular_descuento(_peso, _descuento, _flete_bruto), do: 0

  defp pct(monto, porcentaje), do: div(monto * porcentaje + 50, 100)

  def resumen(embarques, reglas) do
    Cotizador.Lote.resumen(embarques, reglas)
  end
end
