# Script for populating the database. You can run it as:
#
#     mix run priv/repo/seeds.exs
#
# Inside the script, you can read and write to any of your
# repositories directly:
#
#     Thought.Repo.insert!(%Thought.SomeSchema{})
#
# We recommend using the bang functions (`insert!`, `update!`
# and so on) as they will fail if something goes wrong.

alias Thought.Repo
alias Thought.Blog.Tag

system_tags = ["随笔", "技术", "生活", "读书", "灵感", "待办", "思考"]

for name <- system_tags do
  Repo.insert!(
    %Tag{name: name, is_system: true},
    on_conflict: :nothing,
    conflict_target: :name
  )
end
