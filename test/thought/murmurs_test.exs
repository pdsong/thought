defmodule Thought.MurmursTest do
  use Thought.DataCase, async: false

  alias Thought.Murmurs

  setup do
    user = Thought.AccountsFixtures.user_fixture()
    scope = Thought.Accounts.Scope.for_user(user)
    %{scope: scope}
  end

  test "create_murmur/2 creates a murmur", %{scope: scope} do
    {:ok, murmur} = Murmurs.create_murmur(scope, %{content: "Hello world!"})
    assert murmur.content == "Hello world!"
    assert murmur.user_id == scope.user.id
  end

  test "create_murmur/2 fails with long content", %{scope: scope} do
    long_content = String.duplicate("a", 281)
    {:error, changeset} = Murmurs.create_murmur(scope, %{content: long_content})
    assert %{content: ["should be at most 280 character(s)"]} = errors_on(changeset)
  end

  test "list_murmurs/0 returns recent murmurs", %{scope: scope} do
    {:ok, _} = Murmurs.create_murmur(scope, %{content: "First"})
    {:ok, _} = Murmurs.create_murmur(scope, %{content: "Second"})

    murmurs = Murmurs.list_murmurs()
    assert length(murmurs) == 2
    contents = Enum.map(murmurs, & &1.content)
    assert "First" in contents
    assert "Second" in contents
  end

  test "subscribe/0 subscribes to murmur events" do
    assert :ok = Murmurs.subscribe()
  end
end
