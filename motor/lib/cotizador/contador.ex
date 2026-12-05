defmodule Cotizador.Contador do
  @moduledoc "Contador serializado mediante un proceso dueño del estado."
  use GenServer

  @spec nuevo() :: pid()
  def nuevo do
    {:ok, pid} = GenServer.start_link(__MODULE__, 0)
    pid
  end

  @spec total(pid()) :: non_neg_integer()
  def total(contador) do
    GenServer.call(contador, :total)
  end

  @spec incrementar(pid(), (-> any())) :: :ok
  def incrementar(contador, despues_de_leer \\ fn -> :ok end) do
    _valor_leido = GenServer.call(contador, :leer_y_reservar)
    despues_de_leer.()
    :ok
  end

  # Callbacks de GenServer

  @impl true
  def init(inicial) do
    {:ok, inicial}
  end

  @impl true
  def handle_call(:total, _from, total) do
    {:reply, total, total}
  end

  @impl true
  def handle_call(:leer_y_reservar, _from, total) do
    nuevo_total = total + 1
    {:reply, total, nuevo_total}
  end
end
