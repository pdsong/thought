defmodule Thought.Blog.PostImage do
  use Ecto.Schema
  import Ecto.Changeset

  schema "post_images" do
    field :url, :string
    field :key, :string
    belongs_to :post, Thought.Blog.Post
    belongs_to :user, Thought.Accounts.User

    timestamps()
  end

  @doc false
  def changeset(post_image, attrs) do
    post_image
    |> cast(attrs, [:url, :key, :post_id, :user_id])
    |> validate_required([:url, :key, :user_id])
  end
end
