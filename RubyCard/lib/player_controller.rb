# frozen_string_literal: true
require_relative 'fusion'

class PlayerController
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

  def choose_action
    loop do
      puts "\n#{name}'s turn".light_green
      puts "Cards remaining in deck: #{total_remaining}".light_yellow
      show_hand

      puts 'Choose action:'.light_blue
      puts '1) Play a card'
      puts '2) Fuse up to 3 cards and play result'
      print '> '
      choice = $stdin.gets&.chomp

      case choice
      when '1'
        card = choose_single_card
        if card
          @field_card = card
          return { type: :play, card: card }
        end
      when '2'
        fusion_card = choose_fusion
        if fusion_card
          @field_card = fusion_card
          return { type: :play, card: fusion_card }
        end
      else
        puts 'Invalid choice.'.red
      end
    end
  end

  def show_hand
    puts "\nYour hand:".light_green
    if @hand.empty?
      puts "(Hand is empty)".yellow
    else
      @hand.each_with_index do |card, idx|
        puts "#{idx + 1}) #{card}"
      end
    end
  end

  def choose_single_card
    return nil if @hand.empty?

    print 'Select card number to play: '
    idx = $stdin.gets&.to_i
    return nil unless idx && idx.between?(1, @hand.size)

    @hand.delete_at(idx - 1)
  end
def peek_next_card
  @deck.cards.first
end

  def choose_fusion
    return nil if @hand.empty?

    puts 'Enter card numbers to fuse (1-5), separated by spaces (1-3 cards):'
    print '> '
    indices = $stdin.gets&.split&.map(&:to_i)&.uniq || []
    indices.select! { |i| i.between?(1, @hand.size) }

    if indices.empty? || indices.size > 3
      puts 'Invalid selection for fusion.'.red
      return nil
    end

    components = indices.sort.reverse.map { |i| @hand.delete_at(i - 1) }
    fusion_card = Fusion.fuse(components)

    unless fusion_card
      puts 'Fusion failed. Components go to graveyard.'.yellow
      components.each { |c| deck.add_to_graveyard(c) }
      return nil
    end

    puts "Fusion successful! Created #{fusion_card}".magenta
    fusion_card
  end

  def total_remaining
    deck.total_remaining(@hand)
  end
end
