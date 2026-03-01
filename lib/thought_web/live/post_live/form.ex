defmodule ThoughtWeb.PostLive.Form do
  use ThoughtWeb, :live_view

  alias Thought.Blog
  alias Thought.Blog.Post

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:tag_query, "")
     |> assign(:suggested_tags, [])}
  end

  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    post = Blog.get_post!(id)
    tags_string = Enum.map(post.tags, & &1.name) |> Enum.join(", ")

    socket
    |> assign(:page_title, "Edit Post")
    |> assign(:post, post)
    |> assign(:tags_string, tags_string)
    |> assign(:form, to_form(Blog.change_post(post)))
  end

  defp apply_action(socket, :new, _params) do
    post = %Post{}

    socket
    |> assign(:page_title, "New Post")
    |> assign(:post, post)
    |> assign(:tags_string, "")
    |> assign(:form, to_form(Blog.change_post(post)))
  end

  @impl true
  def handle_event("validate", %{"post" => post_params} = params, socket) do
    post = socket.assigns.post

    tags_string = params["tags_string"] || socket.assigns.tags_string

    changeset =
      post
      |> Blog.change_post(post_params, socket.assigns.current_scope)
      |> Map.put(:action, :validate)

    {:noreply,
     socket
     |> assign(:tags_string, tags_string)
     |> assign(:form, to_form(changeset))}
  end

  def handle_event("suggest_tags", %{"value" => tags_string}, socket) do
    parts = String.split(tags_string, ",")
    last_part = List.last(parts) |> String.trim()

    suggested =
      if String.length(last_part) > 0 do
        Blog.list_tags()
        |> Enum.filter(&String.starts_with?(String.downcase(&1.name), String.downcase(last_part)))
        |> Enum.map(& &1.name)
      else
        []
      end

    {:noreply, socket |> assign(:suggested_tags, suggested) |> assign(:tags_string, tags_string)}
  end

  def handle_event("add_tag", %{"tag" => tag}, socket) do
    tags_string = socket.assigns.tags_string
    parts = String.split(tags_string, ",") |> Enum.drop(-1)

    new_tags_string =
      (parts ++ [tag])
      |> Enum.map(&String.trim/1)
      |> Enum.reject(&(&1 == ""))
      |> Enum.join(", ")
      |> Kernel.<>(", ")

    {:noreply,
     socket
     |> assign(:tags_string, new_tags_string)
     |> assign(:suggested_tags, [])}
  end

  def handle_event("save", %{"post" => post_params} = params, socket) do
    # update tags_string from params in case suggest_tags didn't fire last
    tags_string = params["tags_string"] || socket.assigns.tags_string
    socket = assign(socket, :tags_string, tags_string)

    save_post(socket, socket.assigns.live_action, post_params)
  end

  defp save_post(socket, :edit, post_params) do
    tag_names =
      socket.assigns.tags_string
      |> String.split(",")
      |> Enum.map(&String.trim/1)
      |> Enum.reject(&(&1 == ""))

    status = if post_params["publish"] == "true", do: "published", else: "draft"
    params = Map.put(post_params, "status", status)

    case Blog.update_post(socket.assigns.post, params, tag_names, socket.assigns.current_scope) do
      {:ok, post} ->
        {:noreply,
         socket
         |> put_flash(:info, "Post updated successfully")
         |> push_navigate(to: ~p"/posts/#{post}")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, :form, to_form(changeset))}
    end
  end

  defp save_post(socket, :new, post_params) do
    tag_names =
      socket.assigns.tags_string
      |> String.split(",")
      |> Enum.map(&String.trim/1)
      |> Enum.reject(&(&1 == ""))

    status = if post_params["publish"] == "true", do: "published", else: "draft"
    params = Map.put(post_params, "status", status)

    case Blog.create_post(socket.assigns.current_scope, params, tag_names) do
      {:ok, post} ->
        {:noreply,
         socket
         |> put_flash(:info, "Post created successfully")
         |> push_navigate(to: ~p"/posts/#{post}")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end
end
