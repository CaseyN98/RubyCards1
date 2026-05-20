# frozen_string_literal: true

class Deck
  attr_reader :cards, :graveyard

  def initialize(cards)
    @cards = cards.shuffle
    @graveyard = []
  end

  def draw
    @cards.shift
  end

  def add_to_graveyard(card)
    @graveyard << card
  end

  def return_to_hand(card, hand)
    hand << card
  end

  def size
    @cards.size
  end

  def total_remaining(hand)
    @cards.size + hand.size
  end
end
