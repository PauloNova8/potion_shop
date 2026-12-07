defmodule CarafeWeb.PotionControllerTest do
  use CarafeWeb.ConnCase

  test "GET /", %{conn: conn} do
    conn = get(conn, "/")
    assert html_response(conn, 200) =~ "Potion Shop"
  end

  describe "GET /status" do
    test "runs an allowlisted command", %{conn: conn} do
      conn = get(conn, "/status", %{"command" => "whoami"})
      assert html_response(conn, 200)
    end

    test "does not execute shell metacharacter injection", %{conn: conn} do
      marker = Path.join(System.tmp_dir!(), "carafe_injection_#{System.unique_integer([:positive])}")
      File.rm(marker)

      conn = get(conn, "/status", %{"command" => "ls; touch #{marker}"})

      assert html_response(conn, 200) =~ "command not allowed"
      refute File.exists?(marker)
    end

    test "rejects commands that are not allowlisted", %{conn: conn} do
      conn = get(conn, "/status", %{"command" => "cat /etc/passwd"})
      body = html_response(conn, 200)
      assert body =~ "command not allowed"
      refute body =~ "root:"
    end

    test "shows usage hint without a command", %{conn: conn} do
      conn = get(conn, "/status")
      assert html_response(conn, 200) =~ "try ?command=ls"
    end
  end
end
