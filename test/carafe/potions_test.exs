defmodule Carafe.PotionsTest do
  use Carafe.DataCase

  alias Carafe.Potion
  alias Carafe.Potions

  defp insert_potion(name, secret) do
    Repo.insert!(%Potion{name: name, milliliters: 100, price: 10, secret: secret})
  end

  describe "search_potions/1" do
    test "returns matching non-secret potions" do
      insert_potion("Healing Elixir", false)
      insert_potion("Mana Draught", false)

      assert [%Potion{name: "Healing Elixir"}] = Potions.search_potions("Healing")
    end

    test "does not return secret potions" do
      insert_potion("Hidden Elixir", true)

      assert [] = Potions.search_potions("Hidden")
    end

    test "SQL injection payloads are treated as literal text" do
      insert_potion("Public Potion", false)
      insert_potion("Secret Potion", true)

      payloads = [
        "' OR '1'='1",
        "%' OR p.secret = true --",
        "'; DROP TABLE potions; --",
        "' UNION SELECT id, name, milliliters, price, secret FROM potions --"
      ]

      for payload <- payloads do
        assert [] = Potions.search_potions(payload)
      end

      # The table still exists and the secret potion was never exposed
      assert [%Potion{name: "Public Potion"}] = Potions.search_potions("Potion")
    end
  end
end
