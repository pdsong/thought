defmodule Thought.Repo.Migrations.CreateMurmurs do
  use Ecto.Migration

  def change do
    create table(:murmurs) do
      add :content, :text, null: false
      add :user_id, references(:users, on_delete: :delete_all), null: false

      timestamps(updated_at: false)
    end

    create index(:murmurs, [:user_id])
  end
end
