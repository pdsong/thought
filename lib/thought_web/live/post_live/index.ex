defmodule ThoughtWeb.PostLive.Index do
  use ThoughtWeb, :live_view

  alias Thought.Blog
  alias Thought.Murmurs

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket) do
      Murmurs.subscribe()
    end

    murmur_changeset = Murmurs.change_murmur(%Thought.Murmurs.Murmur{})

    socket =
      socket
      |> assign(:murmur_form, to_form(murmur_changeset))
      |> stream(:murmurs, Murmurs.list_murmurs())

    {:ok, socket}
  end

  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :index, params) do
    post_changeset = Blog.change_post(%Thought.Blog.Post{})

    socket
    |> assign(:tag_filter, params["tag"])
    |> assign(:search_query, "")
    |> assign(:page_title, "Home")
    |> assign(:post, nil)
    |> assign(:short_form, to_form(post_changeset))
    |> stream(:posts, Blog.list_posts(tag: params["tag"]), reset: true)
  end

  @impl true
  def handle_event("validate_short", %{"post" => post_params}, socket) do
    changeset =
      %Thought.Blog.Post{}
      |> Blog.change_post(post_params)
      |> Map.put(:action, :validate)

    {:noreply, assign(socket, :short_form, to_form(changeset))}
  end

  @impl true
  def handle_event("search", %{"q" => query}, socket) do
    posts =
      if String.trim(query) == "" do
        Blog.list_posts(tag: socket.assigns.tag_filter)
      else
        Blog.search_posts(query)
      end

    {:noreply,
     socket
     |> assign(:search_query, query)
     |> stream(:posts, posts, reset: true)}
  end

  @impl true
  def handle_event("save_short", %{"post" => post_params}, socket) do
    if socket.assigns[:current_scope] do
      params = Map.put(post_params, "status", "published")

      case Blog.create_post(socket.assigns.current_scope, params, []) do
        {:ok, post} ->
          # fetch post with preloads to match list_posts format
          new_post = Blog.get_post!(post.id)

          {:noreply,
           socket
           |> put_flash(:info, "Status updated successfully.")
           |> stream_insert(:posts, new_post, at: 0)
           |> assign(:short_form, to_form(Blog.change_post(%Thought.Blog.Post{})))}

        {:error, %Ecto.Changeset{} = changeset} ->
          {:noreply, assign(socket, :short_form, to_form(changeset))}
      end
    else
      {:noreply, put_flash(socket, :error, "You must be logged in to post.")}
    end
  end

  @impl true
  def handle_event("validate_murmur", %{"murmur" => murmur_params}, socket) do
    changeset =
      %Thought.Murmurs.Murmur{}
      |> Murmurs.change_murmur(murmur_params)
      |> Map.put(:action, :validate)

    {:noreply, assign(socket, :murmur_form, to_form(changeset))}
  end

  @impl true
  def handle_event("save_murmur", %{"murmur" => murmur_params}, socket) do
    if socket.assigns[:current_scope] do
      case Murmurs.create_murmur(socket.assigns.current_scope, murmur_params) do
        {:ok, _murmur} ->
          {:noreply,
           socket
           |> assign(:murmur_form, to_form(Murmurs.change_murmur(%Thought.Murmurs.Murmur{})))}

        {:error, %Ecto.Changeset{} = changeset} ->
          {:noreply, assign(socket, :murmur_form, to_form(changeset))}
      end
    else
      {:noreply, put_flash(socket, :error, "You must be logged in.")}
    end
  end

  @impl true
  def handle_info({:murmur_created, murmur}, socket) do
    {:noreply, stream_insert(socket, :murmurs, murmur, at: 0)}
  end
end
