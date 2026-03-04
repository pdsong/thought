defmodule ThoughtWeb.PostLive.ShortPostTest do
  use ThoughtWeb.ConnCase, async: false

  import Phoenix.LiveViewTest

  setup %{conn: conn} do
    user = Thought.AccountsFixtures.user_fixture()
    scope = Thought.Accounts.Scope.for_user(user)

    conn = log_in_user(conn, user)

    %{user: user, scope: scope, conn: conn}
  end

  test "creates a short post from index page", %{conn: conn} do
    {:ok, index_live, html} = live(conn, ~p"/")

    # Should show the form because we are logged in
    assert html =~ "What&#39;s on your mind?"
    assert html =~ "short-post-form"

    # invalid post
    assert index_live
           |> form("#short-post-form", post: %{body: ""})
           |> render_change() =~ "can&#39;t be blank"
  end
end
