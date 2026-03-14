defmodule Thought.Repo.Migrations.SetupFts5 do
  use Ecto.Migration

  def up do
    # Create FTS5 virtual table for full-text search on posts
    execute """
    CREATE VIRTUAL TABLE IF NOT EXISTS posts_fts USING fts5(
      title,
      body,
      summary,
      content='posts',
      content_rowid='id'
    );
    """

    # Populate FTS table with existing data
    execute """
    INSERT INTO posts_fts(rowid, title, body, summary)
    SELECT id, COALESCE(title, ''), body, COALESCE(summary, '') FROM posts;
    """

    # Trigger: after INSERT on posts, add to FTS
    execute """
    CREATE TRIGGER IF NOT EXISTS posts_ai AFTER INSERT ON posts BEGIN
      INSERT INTO posts_fts(rowid, title, body, summary)
      VALUES (new.id, COALESCE(new.title, ''), new.body, COALESCE(new.summary, ''));
    END;
    """

    # Trigger: after UPDATE on posts, update FTS
    execute """
    CREATE TRIGGER IF NOT EXISTS posts_au AFTER UPDATE ON posts BEGIN
      INSERT INTO posts_fts(posts_fts, rowid, title, body, summary)
      VALUES ('delete', old.id, COALESCE(old.title, ''), old.body, COALESCE(old.summary, ''));
      INSERT INTO posts_fts(rowid, title, body, summary)
      VALUES (new.id, COALESCE(new.title, ''), new.body, COALESCE(new.summary, ''));
    END;
    """

    # Trigger: after DELETE on posts, remove from FTS
    execute """
    CREATE TRIGGER IF NOT EXISTS posts_ad AFTER DELETE ON posts BEGIN
      INSERT INTO posts_fts(posts_fts, rowid, title, body, summary)
      VALUES ('delete', old.id, COALESCE(old.title, ''), old.body, COALESCE(old.summary, ''));
    END;
    """
  end

  def down do
    execute "DROP TRIGGER IF EXISTS posts_ad;"
    execute "DROP TRIGGER IF EXISTS posts_au;"
    execute "DROP TRIGGER IF EXISTS posts_ai;"
    execute "DROP TABLE IF EXISTS posts_fts;"
  end
end
