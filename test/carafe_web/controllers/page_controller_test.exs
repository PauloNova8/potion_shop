defmodule CarafeWeb.PotionControllerTest do
  use CarafeWeb.ConnCase

  test "GET /", %{conn: conn} do
    conn = get(conn, "/")
    assert html_response(conn, 200) =~ "Potion Shop"
  end

  describe "GET /status" do
    test "shows usage hint without a command", %{conn: conn} do
      conn = get(conn, "/status")
      assert html_response(conn, 200) =~ "try ?command=ls"
    end

    test "runs an allowlisted command", %{conn: conn} do
      conn = get(conn, "/status", %{"command" => "ls"})
      assert html_response(conn, 200)
    end

    test "rejects command injection attempts" do
      marker = Path.join(System.tmp_dir!(), "carafe_injection_#{System.unique_integer([:positive])}")
      File.rm(marker)

      for payload <- ["ls; touch #{marker}", "ls && touch #{marker}", "touch #{marker}", "$(touch #{marker})", "ls | touch #{marker}"] do
        conn = get(build_conn(), "/status", %{"command" => payload})
        assert html_response(conn, 200) =~ "command not allowed"
        refute File.exists?(marker)
      end
    end
  end
end
