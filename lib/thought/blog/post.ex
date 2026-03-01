defmodule Thought.Blog.Post do
  use Ecto.Schema
  import Ecto.Changeset

  schema "posts" do
    field :title, :string
    field :body, :string
    field :summary, :string
    field :status, :string, default: "draft"
    field :published_at, :utc_datetime
    belongs_to :user, Thought.Accounts.User, define_field: false
    field :user_id, :id

    many_to_many :tags, Thought.Blog.Tag, join_through: "posts_tags", on_replace: :delete
    has_many :post_events, Thought.Blog.PostEvent

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(post, attrs, user_scope \\ nil) do
    changeset =
      post
      |> cast(attrs, [:title, :body, :status, :published_at])
      |> validate_required([:body])

    changeset =
      if user_scope do
        put_change(changeset, :user_id, user_scope.user.id)
      else
        changeset
      end

    changeset
    |> generate_summary()
  end

  defp generate_summary(changeset) do
    body = get_field(changeset, :body)
    title = get_field(changeset, :title)

    if body && not is_nil(body) do
      summary = String.slice(body, 0..50)
      summary = if String.length(body) > 50, do: summary <> "...", else: summary
      summary = if title && String.trim(title) != "", do: title, else: summary
      put_change(changeset, :summary, summary)
    else
      changeset
    end
  end
end
