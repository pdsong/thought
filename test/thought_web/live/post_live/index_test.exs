defmodule ThoughtWeb.PostLive.IndexTest do
  use ThoughtWeb.ConnCase, async: false

  import Phoenix.LiveViewTest
  alias Thought.Blog

  setup do
    user = Thought.AccountsFixtures.user_fixture()
    scope = Thought.Accounts.Scope.for_user(user)

    Blog.create_post(
      scope,
      %{body: "This is a test post that will appear on index", status: "published"},
      ["test"]
    )

    %{user: user}
  end

  test "lists posts on index", %{conn: conn} do
    {:ok, _index_live, html} = live(conn, ~p"/")
    assert html =~ "Thought"
    assert html =~ "This is a test post"
    assert html =~ "test"
  end
end
