defmodule Thought.Presence do
  @moduledoc """
  Provides presence tracking for the Thought application.
  Used to show online readers count on post detail pages.
  """
  use Phoenix.Presence,
    otp_app: :thought,
    pubsub_server: Thought.PubSub
end
