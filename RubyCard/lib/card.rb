# frozen_string_literal: true

class Card
  # Attack & defense must be writable for effects to modify them
  attr_accessor :attack, :defense

  # Other fields are read-only
  attr_reader :id, :name, :type,
              :rarity, :effect, :archetype, :kind

  def self.from_hash(h)
    new(
      id:        h['id'],
      name:      h['name'],
      type:      h['type'],
      attack:    h['attack'],
      defense:   h['defense'],
      rarity:    h['rarity'],
      effect:    h['effect'],
      archetype: h['archetype'],
      kind:      h['kind'] || 'monster'
    )
  end

  def initialize(id:, name:, type:, attack:, defense:, rarity:, effect:, archetype:, kind: 'monster')
    @id        = id
    @name      = name
    @type      = type
    @attack    = attack
    @defense   = defense
    @rarity    = rarity
    @effect    = effect
    @archetype = archetype
    @kind      = kind

    # Flags used by the battle engine
    @immune        = false
    @avoid_battle  = false
  end

  # ---------------------------------------------------------
  # TYPE HELPERS
  # ---------------------------------------------------------

  def monster?
    kind == 'monster'
  end

  def spell?
    kind == 'spell'
  end

  # ---------------------------------------------------------
  # STAT SAFETY (no negative ATK/DEF)
  # ---------------------------------------------------------

  def attack=(value)
    @attack = [value, 0].max
  end

  def defense=(value)
    @defense = [value, 0].max
  end

  # ---------------------------------------------------------
  # DISPLAY
  # ---------------------------------------------------------

  def to_s
    rarity_color = case rarity
                   when 'common'    then :white
                   when 'rare'      then :cyan
                   when 'epic'      then :magenta
                   when 'legendary' then :yellow
                   else :white
                   end

    base = "#{name} [#{type}] ATK:#{attack} DEF:#{defense} (#{rarity})"
    base.send(rarity_color)
  end

  # ---------------------------------------------------------
  # SAFE DUPLICATION
  # ---------------------------------------------------------

  def dup
    Card.new(
      id:        id,
      name:      name,
      type:      type,
      attack:    attack,
      defense:   defense,
      rarity:    rarity,
      effect:    effect,
      archetype: archetype,
      kind:      kind
    )
  end
end
