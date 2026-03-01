defmodule ThoughtWeb.PostLive.FormTest do
  use ThoughtWeb.ConnCase, async: false

  import Phoenix.LiveViewTest
  alias Thought.Blog

  @create_attrs %{title: "some title", body: "some body"}
  @update_attrs %{title: "some updated title", body: "some updated body"}
  @invalid_attrs %{body: ""}

  defp create_post(scope) do
    {:ok, post} = Blog.create_post(scope, @create_attrs)
    post
  end

  setup %{conn: conn} do
    user = Thought.AccountsFixtures.user_fixture()
    scope = Thought.Accounts.Scope.for_user(user)

    conn = log_in_user(conn, user)

    %{user: user, scope: scope, conn: conn}
  end

  describe "Form" do
    test "saves new post", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/posts/new")

      assert index_live
             |> form("#post-form", post: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"
    end

    test "updates post within form", %{conn: conn, scope: scope} do
      post = create_post(scope)

      {:ok, show_live, _html} = live(conn, ~p"/posts/#{post.id}/edit")

      assert show_live
             |> form("#post-form", post: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"
    end
  end
end
