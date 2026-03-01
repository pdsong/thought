defmodule ThoughtWeb.PageController do
  use ThoughtWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
