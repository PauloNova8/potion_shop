defmodule CarafeWeb.PotionControllerTest do
  use CarafeWeb.ConnCase, async: true

  import Carafe.AccountsFixtures

  alias Carafe.Potions

  setup :register_and_log_in_user

  defp potion_fixture do
    {:ok, potion} =
      Potions.create_potion(%{name: "Elixir", milliliters: 100, price: 10, secret: false})

    potion
  end

  describe "POST /potion/review/:id" do
    test "attributes the review to the logged-in user", %{conn: conn, user: user} do
      potion = potion_fixture()

      conn =
        post(conn, Routes.potion_path(conn, :create_review, potion.id), %{
          "review" => %{"body" => "Great", "score" => "5", "email" => user.email}
        })

      assert redirected_to(conn) == Routes.potion_path(conn, :show, potion.id)
      assert [review] = Potions.get_reviews(potion.id)
      assert review.user_id == user.id
    end

    test "ignores a client-supplied email/user_id of another user", %{conn: conn, user: user} do
      potion = potion_fixture()
      victim = user_fixture()

      conn =
        post(conn, Routes.potion_path(conn, :create_review, potion.id), %{
          "review" => %{
            "body" => "Spoofed",
            "score" => "1",
            "email" => victim.email,
            "user_id" => to_string(victim.id)
          }
        })

      assert redirected_to(conn) == Routes.potion_path(conn, :show, potion.id)
      assert [review] = Potions.get_reviews(potion.id)
      assert review.user_id == user.id
      refute review.user_id == victim.id
    end

    test "requires authentication" do
      potion = potion_fixture()
      conn = build_conn()

      conn =
        post(conn, Routes.potion_path(conn, :create_review, potion.id), %{
          "review" => %{"body" => "x", "score" => "5", "email" => "a@example.com"}
        })

      assert redirected_to(conn) == Routes.user_session_path(conn, :new)
      assert [] = Potions.get_reviews(potion.id)
    end
  end
end
