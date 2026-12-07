defmodule Carafe.PotionsTest do
  use Carafe.DataCase

  alias Carafe.Potions

  setup do
    {:ok, _} =
      Potions.create_potion(%{name: "Healing Draught", milliliters: 100, price: 10, secret: false})

    {:ok, _} =
      Potions.create_potion(%{name: "Hidden Elixir", milliliters: 50, price: 99, secret: true})

    :ok
  end

  describe "search_potions/1" do
    test "returns matching public potions" do
      assert [%{name: "Healing Draught"}] = Potions.search_potions("Healing")
    end

    test "does not return secret potions" do
      assert [] = Potions.search_potions("Hidden")
    end

    test "SQL injection payloads are treated as literal text" do
      assert [] = Potions.search_potions("' OR 1=1 --")
      assert [] = Potions.search_potions("%' OR p.secret = true OR p.name LIKE '%")
      assert [] = Potions.search_potions("x%' UNION SELECT id, name, milliliters, price, secret FROM potions --")
    end
  end
end
