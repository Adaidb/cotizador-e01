defmodule Cotizador.Lote do
  def resumen([], _reglas) do
    %{
      cotizados: 0,
      rechazados: [],
      total: 0,
      por_puente: %{comercio_mundial: 0, colombia: 0}
    }
  end

  def resumen(embarques, reglas) do
    padre = self()

    embarques
    |> Enum.with_index()
    |> Enum.each(fn {embarque, indice} ->
      spawn(fn ->
        resultado = Cotizador.cotizar(embarque, reglas)
        send(padre, {:resultado_lote, indice, embarque, resultado})
      end)
    end)

    mensajes =
      for _ <- embarques do
        receive do
          {:resultado_lote, indice, embarque, resultado} ->
            {indice, embarque, resultado}
        end
      end

    mensajes
    |> Enum.sort_by(fn {indice, _embarque, _resultado} -> indice end)
    |> Enum.reduce(
      %{cotizados: 0, rechazados: [], total: 0, por_puente: %{comercio_mundial: 0, colombia: 0}},
      fn {_indice, embarque, resultado}, resumen ->
        case resultado do
          {:ok, cotizacion} ->
            puente = embarque.puente

            resumen
            |> Map.update!(:cotizados, &(&1 + 1))
            |> Map.update!(:total, &(&1 + cotizacion.total))
            |> Map.update!(:por_puente, fn totales ->
              Map.update!(totales, puente, &(&1 + cotizacion.total))
            end)

          {:error, motivo} ->
            Map.update!(resumen, :rechazados, &(&1 ++ [{embarque.id, motivo}]))

          otro ->
            raise "Resultado inesperado de Cotizador.cotizar/2: #{inspect(otro)}"
        end
      end
    )
  end
end
