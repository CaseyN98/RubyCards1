# frozen_string_literal: true

require 'json'

class Fusion
  DATA_DIR      = File.join(__dir__, '..', 'data')
  RECIPES_PATH  = File.join(DATA_DIR, 'fusion_recipes.json')
  RESULTS_PATH  = File.join(DATA_DIR, 'fusion_results.json')

  @recipes = nil
  @results = nil

  class << self

    # -------------------------
    # PUBLIC ACCESSORS
    # -------------------------

    def recipes
      load_data
      @recipes
    end

    def results
      load_data
      @results
    end

    # -------------------------
    # MAIN FUSION ENTRY POINT
    # -------------------------

    def fuse(components)
      return nil if components.empty? || components.size > 3

      load_data

      recipe = find_matching_recipe(components)
      return nil unless recipe

      result_id = recipe["result"]
      build_result_card(result_id, components)
    end

    private

    # -------------------------
    # DATA LOADING
    # -------------------------

    def load_data
      return if @recipes && @results

      @recipes = JSON.parse(File.read(RECIPES_PATH))
      @results = JSON.parse(File.read(RESULTS_PATH))
    end

    # -------------------------
    # RECIPE MATCHING
    # -------------------------

    def find_matching_recipe(components)
      @recipes.find { |recipe| matches_recipe?(recipe, components) }
    end

def matches_recipe?(recipe, components)
  rules = recipe["components"]

  # Must match exact number of components
  return false unless rules.size == components.size

  # Normalize card attributes for matching
  pool = components.map do |c|
    {
      card: c,
      name: c.name.downcase,
      type: c.type.downcase,
      kind: c.kind.downcase,
      rarity: c.rarity.downcase,
      archetype: c.archetype.downcase
    }
  end

  used = []

  rules.each do |rule|
    key   = rule["match"].downcase.to_sym
    value = rule["value"].downcase

    match = pool.find do |entry|
      next if used.include?(entry[:card])
      entry[key] == value
    end

    return false unless match

    used << match[:card]
  end

  true
end


    # -------------------------
    # BUILD RESULT CARD
    # -------------------------

    def build_result_card(result_id, components)
      result = @results.find { |r| r["id"] == result_id }
      return nil unless result

      # Special case: empowered monster uses base monster stats
      if result_id == "empowered_monster"
        base = components.find(&:monster?)
        return Card.new(
          id:        "empowered_#{base.id}",
          name:      "Empowered #{base.name}",
          type:      base.type,
          attack:    base.attack + 10,
          defense:   base.defense + 10,
          rarity:    "epic",
          effect:    "Spell + Monster + Spell fusion. Gains +10 ATK/DEF.",
          archetype: base.archetype,
          kind:      "monster"
        )
      end

      # Normal fusion result
      Card.new(
        id:        result["id"],
        name:      result["name"],
        type:      result["type"],
        attack:    result["attack"],
        defense:   result["defense"],
        rarity:    result["rarity"],
        effect:    result["effect"],
        archetype: result["archetype"],
        kind:      result["kind"]
      )
    end
  end
end
