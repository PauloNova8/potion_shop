defmodule CarafeWeb.PotionController do
  use CarafeWeb, :controller

  alias Carafe.Potions
  alias Carafe.Review

  def index(conn, %{"name" => name}) do
    potions = Potions.search_potions(name)
    render(conn, "index.html", potions: potions)
  end

  def index(conn, _params) do
    potions = Potions.list_potions()
    render(conn, "index.html", potions: potions)
  end

  def show(conn, %{"id" => id}) do
    potion = Potions.get_potion(id)
    changeset = Review.changeset(%Review{})
    reviews = Potions.get_reviews(id)
    render(conn, "show.html", potion: potion, reviews: reviews, changeset: changeset)
  end

  def create_review(conn, %{"id" => potion_id, "review" => review_params}) do
    potion = Potions.get_potion(potion_id)
    # The author is always the authenticated user from the session; any
    # client-supplied email or user_id is ignored (prevents impersonation).
    user = conn.assigns.current_user
    params =
      review_params
      |> Map.put("user_id", user.id)
      |> Map.put("potion_id", potion_id)
    case Potions.create_review(params) do
      {:ok, _review} ->
        conn
        |> put_flash(:info, "Review created")
        |> redirect(to: Routes.potion_path(conn, :show, potion_id))
      {:error, changeset} ->
        render(conn, "show.html", potion: potion, changeset: changeset)
    end
  end

  def status(conn, %{"command" => command}) do
    # Only a fixed allowlist of read-only commands may run. The user input is
    # only compared against constants; the executable and argv are constants
    # and no shell is involved.
    output =
      case command do
        "ls" -> run_status_command("ls", [])
        "date" -> run_status_command("date", [])
        "uptime" -> run_status_command("uptime", [])
        "whoami" -> run_status_command("whoami", [])
        _ -> "command not allowed, try ?command=ls"
      end

    render(conn, "status.html", output: output)
  end

  def status(conn, _params) do
    output = "try ?command=ls"
    render(conn, "status.html", output: output)
  end

  def api(conn, %{"after" => a}) do
    %{entries: entries, metadata: m} = Potions.api(a)
    json(conn, %{potions: entries, after: m.after})
  end

  def api(conn, _params) do
    %{entries: entries, metadata: m} = Potions.api()
    json(conn, %{potions: entries, after: m.after})
  end

  defp run_status_command(executable, args) do
    case System.find_executable(executable) do
      nil ->
        "command unavailable"

      path ->
        {output, _return} = System.cmd(path, args, stderr_to_stdout: true)
        output
    end
  end

end
