# frozen_string_literal: true
require_relative 'fusion'

class AIController
  attr_reader :name, :deck, :hand
  attr_accessor :field_card

  HAND_SIZE = 5

  def initialize(name, deck)
    @name = name
    @deck = deck
    @hand = []
    @field_card = nil
    draw_starting_hand
  end

  # ---------------------------------------------------------
  # DRAWING + HAND MANAGEMENT
  # ---------------------------------------------------------

  def draw_starting_hand
    HAND_SIZE.times { draw_card }
  end

  def draw_card
    card = deck.draw
    @hand << card if card
  end

  def return_to_hand(card)
    return unless card
    @hand << card
  end

  def send_to_graveyard(card)
    return unless card
    deck.add_to_graveyard(card)
  end

  def peek_next_card
    @deck.cards.first
  end

  # ---------------------------------------------------------
  # AI DECISION LOGIC
  # ---------------------------------------------------------

  def choose_action
    # 20% chance to attempt a random fusion if 2+ cards in hand
    if @hand.size >= 2 && rand < 0.20
      fusion_card = try_random_fusion
      if fusion_card
        @field_card = fusion_card
        return { type: :play, card: fusion_card }
      end
    end

    # Otherwise play highest attack monster
    card = choose_best_monster || @hand.sample
    @hand.delete(card)

    @field_card = card
    { type: :play, card: card }
  end

  # ---------------------------------------------------------
  # FUSION LOGIC
  # ---------------------------------------------------------

  def try_random_fusion
    count = [2, 3].sample
    return nil if @hand.size < count

    # Randomly pick card indices
    indices = (0...@hand.size).to_a.sample(count).sort.reverse
    components = indices.map { |i| @hand.delete_at(i) }

    fusion_card = Fusion.fuse(components)

    unless fusion_card
      # Failed fusion → components go to graveyard
      components.each { |c| deck.add_to_graveyard(c) }
      return nil
    end

    fusion_card
  end

  # ---------------------------------------------------------
  # MONSTER SELECTION
  # ---------------------------------------------------------

  def choose_best_monster
    monsters = @hand.select(&:monster?)
    return nil if monsters.empty?
    monsters.max_by(&:attack)
  end

  # ---------------------------------------------------------
  # DECK COUNT
  # ---------------------------------------------------------

  def total_remaining
    deck.total_remaining(@hand)
  end
end
