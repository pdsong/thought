defmodule Thought.Blog.SearchTest do
  use Thought.DataCase, async: false

  alias Thought.Blog

  setup do
    user = Thought.AccountsFixtures.user_fixture()
    scope = Thought.Accounts.Scope.for_user(user)

    {:ok, post1} = Blog.create_post(scope, %{body: "Learning Elixir is fun", status: "published"})
    {:ok, post2} = Blog.create_post(scope, %{body: "Phoenix LiveView rocks", status: "published"})

    %{post1: post1, post2: post2}
  end

  test "search_posts returns matching posts", %{post1: post1} do
    results = Blog.search_posts("Elixir")
    assert length(results) == 1
    assert hd(results).id == post1.id
  end

  test "search_posts returns empty for no match" do
    results = Blog.search_posts("nonexistent")
    assert results == []
  end

  test "search_posts returns empty for blank query" do
    assert Blog.search_posts("") == []
    assert Blog.search_posts(nil) == []
  end
end
