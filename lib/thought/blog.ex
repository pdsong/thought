defmodule Thought.Blog do
  @moduledoc """
  The Blog context.
  """

  import Ecto.Query, warn: false
  alias Thought.Repo

  alias Thought.Blog.Post
  alias Thought.Blog.PostEvent
  alias Thought.Blog.Tag

  @doc """
  Returns the list of posts.
  """
  def list_posts(opts \\ []) do
    query =
      from p in Post,
        order_by: [desc: p.published_at, desc: p.inserted_at],
        preload: [:tags, :user]

    query =
      if tag_name = Keyword.get(opts, :tag) do
        from p in query,
          join: t in assoc(p, :tags),
          where: t.name == ^tag_name
      else
        query
      end

    Repo.all(query)
  end

  @doc """
  Searches posts using SQLite FTS5 full-text search.
  Returns posts matching the query string.
  """
  def search_posts(search_query) when is_binary(search_query) and search_query != "" do
    # Sanitize query for FTS5: append * for prefix matching
    sanitized =
      search_query
      |> String.replace(~r/[^\w\s\p{Han}\p{Hiragana}\p{Katakana}]/u, "")
      |> String.trim()

    if sanitized == "" do
      []
    else
      fts_query = sanitized <> "*"

      sql = """
      SELECT p.id FROM posts p
      INNER JOIN posts_fts ON posts_fts.rowid = p.id
      WHERE posts_fts MATCH ?1
      ORDER BY rank
      """

      case Repo.query(sql, [fts_query]) do
        {:ok, %{rows: rows}} ->
          ids = Enum.map(rows, fn [id] -> id end)

          from(p in Post, where: p.id in ^ids, preload: [:tags, :user])
          |> Repo.all()

        _ ->
          []
      end
    end
  end

  def search_posts(_), do: []

  @doc """
  Gets a single post.
  """
  def get_post!(id), do: Repo.get!(Post, id) |> Repo.preload([:tags, :user])

  @doc """
  Creates a post.
  """
  def create_post(user_scope, attrs \\ %{}, tag_names \\ []) do
    tags = fetch_or_create_tags(tag_names, user_scope)

    %Post{}
    |> Post.changeset(attrs, user_scope)
    |> Ecto.Changeset.put_assoc(:tags, tags)
    |> Repo.insert()
    |> case do
      {:ok, post} ->
        record_post_event(post, "created", user_scope)
        if post.status == "published", do: record_post_event(post, "published", user_scope)
        {:ok, post}

      {:error, changeset} ->
        {:error, changeset}
    end
  end

  @doc """
  Updates a post.
  """
  def update_post(%Post{} = post, attrs, tag_names, user_scope) do
    tags = fetch_or_create_tags(tag_names, user_scope)

    old_status = post.status

    post
    |> Repo.preload(:tags)
    |> Post.changeset(attrs, user_scope)
    |> Ecto.Changeset.put_assoc(:tags, tags)
    |> Repo.update()
    |> case do
      {:ok, updated_post} ->
        record_post_event(updated_post, "updated", user_scope)

        if old_status != "published" and updated_post.status == "published" do
          record_post_event(updated_post, "published", user_scope)
        end

        if old_status == "published" and updated_post.status != "published" do
          record_post_event(updated_post, "unpublished", user_scope)
        end

        {:ok, updated_post}

      {:error, changeset} ->
        {:error, changeset}
    end
  end

  @doc """
  Deletes a post.
  """
  def delete_post(%Post{} = post) do
    Repo.delete(post)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking post changes.
  """
  def change_post(%Post{} = post, attrs \\ %{}, user_scope \\ nil) do
    Post.changeset(post, attrs, user_scope)
  end

  # --- Tags ---

  def list_tags do
    Repo.all(Tag)
  end

  def get_tag!(id), do: Repo.get!(Tag, id)

  def fetch_or_create_tags([], _user_scope), do: []

  def fetch_or_create_tags(tag_names, user_scope) do
    tag_names = Enum.map(tag_names, &String.trim/1) |> Enum.reject(&(&1 == "")) |> Enum.uniq()

    existing_tags = Repo.all(from t in Tag, where: t.name in ^tag_names)
    existing_names = Enum.map(existing_tags, & &1.name)

    new_names = tag_names -- existing_names

    new_tags =
      Enum.map(new_names, fn name ->
        %Tag{}
        |> Tag.changeset(%{name: name}, user_scope)
        |> Repo.insert!()
      end)

    existing_tags ++ new_tags
  end

  # --- Events ---

  defp record_post_event(post, action, user_scope) do
    %PostEvent{}
    |> PostEvent.changeset(%{action: action, post_id: post.id}, user_scope)
    |> Repo.insert!()
  end

  def list_post_events(%Post{} = post) do
    Repo.all(from e in PostEvent, where: e.post_id == ^post.id, order_by: [desc: e.inserted_at])
  end
end
