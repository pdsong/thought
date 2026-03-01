defmodule ThoughtWeb.PostLive.ShowTest do
  use ThoughtWeb.ConnCase, async: false

  import Phoenix.LiveViewTest
  alias Thought.Blog

  setup do
    user = Thought.AccountsFixtures.user_fixture()
    scope = Thought.Accounts.Scope.for_user(user)

    {:ok, post} =
      Blog.create_post(
        scope,
        %{body: "This is a detailed body of a test post", status: "published"},
        ["detail", "test"]
      )

    %{user: user, post: post}
  end

  test "displays post details", %{conn: conn, post: post} do
    {:ok, _show_live, html} = live(conn, ~p"/posts/#{post.id}")

    assert html =~ post.summary
    assert html =~ "This is a detailed body"
    assert html =~ "detail"
  end
end
