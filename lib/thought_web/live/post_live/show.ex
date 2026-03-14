defmodule ThoughtWeb.PostLive.Show do
  use ThoughtWeb, :live_view

  alias Thought.Blog
  alias Thought.Presence

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    post = Blog.get_post!(id)
    topic = "post:#{id}"

    if connected?(socket) do
      Phoenix.PubSub.subscribe(Thought.PubSub, topic)

      # Track this user's presence
      user_id =
        if socket.assigns[:current_scope] do
          "user:#{socket.assigns.current_scope.user.id}"
        else
          "anon:#{System.unique_integer([:positive])}"
        end

      Presence.track(self(), topic, user_id, %{
        joined_at: DateTime.utc_now()
      })
    end

    reader_count = topic |> Presence.list() |> map_size()

    {:ok,
     socket
     |> assign(:page_title, post.title || post.summary)
     |> assign(:post, post)
     |> assign(:reader_count, reader_count)}
  end

  @impl true
  def handle_params(_params, _url, socket) do
    {:noreply, socket}
  end

  @impl true
  def handle_info(%Phoenix.Socket.Broadcast{event: "presence_diff"}, socket) do
    topic = "post:#{socket.assigns.post.id}"
    reader_count = topic |> Presence.list() |> map_size()
    {:noreply, assign(socket, :reader_count, reader_count)}
  end
end
