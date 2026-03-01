defmodule Thought.Repo do
  use Ecto.Repo,
    otp_app: :thought,
    adapter: Ecto.Adapters.Postgres
end
