defmodule CarafeWeb.PotionControllerTest do
  use CarafeWeb.ConnCase

  test "GET /", %{conn: conn} do
    conn = get(conn, "/")
    assert html_response(conn, 200) =~ "Potion Shop"
  end

  describe "GET /status" do
    test "runs an allowlisted command", %{conn: conn} do
      conn = get(conn, "/status", %{"command" => "date"})
      assert html_response(conn, 200)
    end

    test "rejects shell metacharacters and does not execute them", %{conn: conn} do
      marker = Path.join(System.tmp_dir!(), "carafe_cmd_injection_#{System.unique_integer([:positive])}")
      on_exit(fn -> File.rm(marker) end)

      conn = get(conn, "/status", %{"command" => "ls; touch #{marker}"})

      assert html_response(conn, 200) =~ "command not allowed"
      refute File.exists?(marker)
    end

    test "rejects commands that are not on the allowlist", %{conn: conn} do
      conn = get(conn, "/status", %{"command" => "cat /etc/passwd"})
      body = html_response(conn, 200)
      assert body =~ "command not allowed"
      refute body =~ "root:"
    end
  end
end
