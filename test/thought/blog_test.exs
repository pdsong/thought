defmodule Thought.BlogTest do
  use Thought.DataCase

  alias Thought.Blog

  setup do
    user = Thought.AccountsFixtures.user_fixture()
    scope = Thought.Accounts.Scope.for_user(user)
    {:ok, user_scope: scope}
  end

  describe "posts" do
    test "create_post/3 creates a post and its events", %{user_scope: user_scope} do
      attrs = %{body: "Here is the body of the post", title: "Hello", status: "published"}

      assert {:ok, post} = Blog.create_post(user_scope, attrs, ["elixir", "phoenix"])
      assert post.title == "Hello"
      assert post.summary == "Hello"
      assert post.status == "published"

      # verify tags are created and associated
      post = Blog.get_post!(post.id)
      assert length(post.tags) == 2
      assert Enum.any?(post.tags, &(&1.name == "elixir"))

      # verify events are recorded
      events = Blog.list_post_events(post)
      assert length(events) == 2
      event_actions = Enum.map(events, & &1.action)
      assert "created" in event_actions
      assert "published" in event_actions
    end

    test "update_post/4 updates a post and records diff events", %{user_scope: user_scope} do
      {:ok, post} = Blog.create_post(user_scope, %{body: "Draft", status: "draft"}, ["drafting"])

      assert {:ok, updated_post} =
               Blog.update_post(
                 post,
                 %{body: "Ready", status: "published"},
                 ["drafting", "finished"],
                 user_scope
               )

      assert updated_post.status == "published"
      assert length(updated_post.tags) == 2

      events = Blog.list_post_events(updated_post)
      # created (1), updated (1), published (1) - total 3 events
      event_actions = Enum.map(events, & &1.action)
      assert "created" in event_actions
      assert "updated" in event_actions
      assert "published" in event_actions
      assert length(events) == 3

      # Now unpublish
      assert {:ok, final_post} =
               Blog.update_post(updated_post, %{status: "draft"}, ["finished"], user_scope)

      events = Blog.list_post_events(final_post)
      # added "updated", "unpublished"
      assert "unpublished" in Enum.map(events, & &1.action)
    end

    test "list_posts/1 with tag filter", %{user_scope: user_scope} do
      Blog.create_post(user_scope, %{body: "First"}, ["tagA", "tagB"])
      Blog.create_post(user_scope, %{body: "Second"}, ["tagB", "tagC"])

      all_posts = Blog.list_posts()
      assert length(all_posts) == 2

      filtered = Blog.list_posts(tag: "tagA")
      assert length(filtered) == 1
      assert hd(filtered).body == "First"
    end
  end
end
