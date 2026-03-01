defmodule Thought.Blog.PostEvent do
  use Ecto.Schema
  import Ecto.Changeset

  schema "post_events" do
    field :action, :string
    belongs_to :post, Thought.Blog.Post, define_field: false
    field :post_id, :id
    belongs_to :user, Thought.Accounts.User, define_field: false
    field :user_id, :id

    timestamps(type: :utc_datetime, updated_at: false)
  end

  @doc false
  def changeset(post_event, attrs, user_scope) do
    post_event
    |> cast(attrs, [:action, :post_id])
    |> validate_required([:action, :post_id])
    |> put_change(:user_id, user_scope.user.id)
  end
end
