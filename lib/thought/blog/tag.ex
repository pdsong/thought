defmodule Thought.Blog.Tag do
  use Ecto.Schema
  import Ecto.Changeset

  schema "tags" do
    field :name, :string
    field :is_system, :boolean, default: false
    field :user_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(tag, attrs, user_scope) do
    tag
    |> cast(attrs, [:name, :is_system])
    |> validate_required([:name])
    |> unique_constraint(:name)
    |> put_change(:user_id, user_scope.user.id)
  end
end
