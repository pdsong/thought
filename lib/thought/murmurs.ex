defmodule Thought.Murmurs do
  @moduledoc """
  The Murmurs context for short messages (similar to tweets).
  """

  import Ecto.Query, warn: false
  alias Thought.Repo
  alias Thought.Murmurs.Murmur

  @topic "murmurs"

  @doc """
  Returns the list of recent murmurs.
  """
  def list_murmurs(limit \\ 50) do
    from(m in Murmur,
      order_by: [desc: m.inserted_at],
      limit: ^limit,
      preload: [:user]
    )
    |> Repo.all()
  end

  @doc """
  Creates a murmur and broadcasts it via PubSub.
  """
  def create_murmur(user_scope, attrs \\ %{}) do
    %Murmur{}
    |> Murmur.changeset(attrs, user_scope)
    |> Repo.insert()
    |> case do
      {:ok, murmur} ->
        murmur = Repo.preload(murmur, :user)
        broadcast({:ok, murmur}, :murmur_created)
        {:ok, murmur}

      error ->
        error
    end
  end

  @doc """
  Deletes a murmur.
  """
  def delete_murmur(%Murmur{} = murmur) do
    Repo.delete(murmur)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking murmur changes.
  """
  def change_murmur(%Murmur{} = murmur, attrs \\ %{}) do
    Murmur.changeset(murmur, attrs)
  end

  # --- PubSub ---

  def subscribe do
    Phoenix.PubSub.subscribe(Thought.PubSub, @topic)
  end

  defp broadcast({:ok, murmur}, event) do
    Phoenix.PubSub.broadcast(Thought.PubSub, @topic, {event, murmur})
    {:ok, murmur}
  end

  defp broadcast({:error, _} = error, _event), do: error
end
