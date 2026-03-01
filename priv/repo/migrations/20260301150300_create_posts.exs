defmodule Thought.Repo.Migrations.CreatePosts do
  use Ecto.Migration

  def change do
    create table(:posts) do
      add :title, :string
      add :body, :text, null: false
      add :summary, :string
      add :status, :string, default: "draft", null: false
      add :published_at, :utc_datetime
      add :user_id, references(:users, type: :id, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create index(:posts, [:user_id])
  end
end
