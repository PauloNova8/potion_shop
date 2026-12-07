defmodule Carafe.PotionsTest do
  use Carafe.DataCase

  alias Carafe.Potions

  defp potion_fixture(attrs) do
    {:ok, potion} =
      Potions.create_potion(
        Enum.into(attrs, %{name: "Elixir", milliliters: 100, price: 10, secret: false})
      )

    potion
  end

  describe "search_potions/1" do
    test "returns public potions matching the name" do
      potion_fixture(%{name: "Healing Draught"})
      potion_fixture(%{name: "Mana Elixir"})

      assert [%{name: "Healing Draught"}] = Potions.search_potions("Healing")
    end

    test "does not return secret potions" do
      potion_fixture(%{name: "Secret Brew", secret: true})

      assert [] = Potions.search_potions("Secret")
    end

    test "treats SQL injection payloads as literal text" do
      potion_fixture(%{name: "Public Potion"})
      potion_fixture(%{name: "Hidden Potion", secret: true})

      # Would expose secret potions if interpolated into the SQL string.
      assert [] = Potions.search_potions("zzz%' OR p.secret = true OR p.name LIKE '%")
      assert [] = Potions.search_potions("' OR '1'='1")
      assert [] = Potions.search_potions("'; DROP TABLE potions; --")

      # Table is intact and secret potions remain hidden.
      assert [%{name: "Public Potion"}] = Potions.search_potions("Potion")
    end
  end
end
