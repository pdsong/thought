defmodule Thought.Murmurs.Murmur do
  use Ecto.Schema
  import Ecto.Changeset

  schema "murmurs" do
    field :content, :string
    belongs_to :user, Thought.Accounts.User

    timestamps(updated_at: false)
  end

  @doc false
  def changeset(murmur, attrs, user_scope \\ nil) do
    murmur
    |> cast(attrs, [:content])
    |> validate_required([:content])
    |> validate_length(:content, max: 280)
    |> maybe_put_user_id(user_scope)
  end

  defp maybe_put_user_id(changeset, nil), do: changeset

  defp maybe_put_user_id(changeset, %{user: %{id: user_id}}) do
    put_change(changeset, :user_id, user_id)
  end
end
