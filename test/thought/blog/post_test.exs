defmodule Thought.Blog.PostTest do
  use Thought.DataCase

  alias Thought.Blog.Post
  alias Thought.Accounts

  setup do
    user = Thought.AccountsFixtures.user_fixture()
    scope = Accounts.Scope.for_user(user)
    {:ok, user_scope: scope}
  end

  describe "changeset/3" do
    test "requires body", %{user_scope: user_scope} do
      changeset = Post.changeset(%Post{}, %{}, user_scope)
      assert %{body: ["can't be blank"]} = errors_on(changeset)
    end

    test "generates summary from body automatically", %{user_scope: user_scope} do
      body_text = "这是一个非常长的博文正文，如果超出一定的字数，它将自动截取前 50 个字作为这篇博文的摘要。这个测试确保我们可以没有问题地自动提取出来我们所需要的东西。"

      changeset = Post.changeset(%Post{}, %{body: body_text}, user_scope)
      assert changeset.valid?
      summary = Ecto.Changeset.get_change(changeset, :summary)
      # 50 characters + "..."
      assert String.length(summary) == 51 + 3
      assert String.ends_with?(summary, "...")
    end

    test "prefers title for summary if provided", %{user_scope: user_scope} do
      body_text = "正文内容很短"
      changeset = Post.changeset(%Post{}, %{title: "这是明确的标题", body: body_text}, user_scope)
      assert changeset.valid?
      assert Ecto.Changeset.get_change(changeset, :summary) == "这是明确的标题"
    end
  end
end
