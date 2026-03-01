defmodule ThoughtWeb.PostLive.Show do
  use ThoughtWeb, :live_view

  alias Thought.Blog

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    post = Blog.get_post!(id)

    {:ok,
     socket
     |> assign(:page_title, post.title || post.summary)
     |> assign(:post, post)}
  end

  @impl true
  def handle_params(_params, _url, socket) do
    {:noreply, socket}
  end
end
