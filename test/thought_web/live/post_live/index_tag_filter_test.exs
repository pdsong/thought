defmodule ThoughtWeb.PostLive.IndexTagFilterTest do
  use ThoughtWeb.ConnCase, async: false

  import Phoenix.LiveViewTest
  alias Thought.Blog

  setup %{conn: conn} do
    user = Thought.AccountsFixtures.user_fixture()
    scope = Thought.Accounts.Scope.for_user(user)
    conn = log_in_user(conn, user)

    Blog.create_post(scope, %{body: "Elixir post", status: "published"}, ["elixir"])
    Blog.create_post(scope, %{body: "Phoenix post", status: "published"}, ["phoenix"])

    %{user: user, conn: conn}
  end

  test "lists all posts when no filter is applied", %{conn: conn} do
    {:ok, _index_live, html} = live(conn, ~p"/")

    assert html =~ "Elixir post"
    assert html =~ "Phoenix post"
    assert html =~ "elixir"
    assert html =~ "phoenix"
  end

  test "filters posts by tag via url param", %{conn: conn} do
    {:ok, _index_live, html} = live(conn, ~p"/?tag=elixir")

    assert html =~ "Elixir post"
    assert html =~ "Filtered by tag"
    refute html =~ "Phoenix post"
  end
end
