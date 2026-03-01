defmodule ThoughtWeb.PostLive.Index do
  use ThoughtWeb, :live_view

  alias Thought.Blog

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket) do
      # Subscribe to events in future tasks
    end

    {:ok, stream(socket, :posts, Blog.list_posts())}
  end

  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :index, _params) do
    socket
    |> assign(:page_title, "Home")
    |> assign(:post, nil)
  end
end
