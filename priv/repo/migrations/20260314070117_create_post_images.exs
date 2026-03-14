defmodule Thought.Repo.Migrations.CreatePostImages do
  use Ecto.Migration

  def change do
    create table(:post_images) do
      add :url, :string, null: false
      add :key, :string, null: false
      add :post_id, references(:posts, on_delete: :delete_all)
      add :user_id, references(:users, on_delete: :delete_all), null: false

      timestamps()
    end

    create index(:post_images, [:post_id])
    create index(:post_images, [:user_id])
  end
end
