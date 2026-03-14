defmodule Thought.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      ThoughtWeb.Telemetry,
      Thought.Repo,
      {DNSCluster, query: Application.get_env(:thought, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: Thought.PubSub},
      Thought.Presence,
      # Start a worker by calling: Thought.Worker.start_link(arg)
      # {Thought.Worker, arg},
      # Start to serve requests, typically the last entry
      ThoughtWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: Thought.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    ThoughtWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
