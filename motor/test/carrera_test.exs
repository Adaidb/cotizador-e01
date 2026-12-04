defmodule Cotizador.CarreraTest do
  use ExUnit.Case, async: true

  alias Cotizador.Contador

  @timeout_ms 1_000

  test "dos incrementos concurrentes no pierden actualizaciones" do
    test_pid = self()
    contador = Contador.nuevo()

    callback = fn ->
      send(test_pid, {:lei, self()})

      receive do
        :continuar -> :ok
      after
        @timeout_ms -> flunk("tiempo agotado esperando :continuar en el proceso")
      end
    end

    {pid_a, ref_a} =
      spawn_monitor(fn ->
        Contador.incrementar(contador, callback)
      end)

    {pid_b, ref_b} =
      spawn_monitor(fn ->
        Contador.incrementar(contador, callback)
      end)

    assert_receive {:lei, ^pid_a}, @timeout_ms
    assert_receive {:lei, ^pid_b}, @timeout_ms

    send(pid_a, :continuar)
    send(pid_b, :continuar)

    assert_receive {:DOWN, ^ref_a, :process, ^pid_a, :normal}, @timeout_ms
    assert_receive {:DOWN, ^ref_b, :process, ^pid_b, :normal}, @timeout_ms

    assert Contador.total(contador) == 2
  end
end
