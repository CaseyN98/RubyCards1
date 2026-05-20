# frozen_string_literal: true

require 'json'
require 'colorize'

require_relative 'menu'
require_relative 'deck'
require_relative 'card'
require_relative 'battle'
require_relative 'player_controller'
require_relative 'ai_controller'
require_relative 'draft'
require_relative 'fusion'
require_relative 'recipe_viewer'

class Game
  DATA_DIR = File.join(__dir__, '..', 'data')

  def start
    Menu.show_title
    cards = load_cards

    # default deck files
    player_deck_file   = 'starter.json'
    opponent_deck_file = 'opponent_easy.json'

    loop do
      mode = Menu.show_main_menu(cards)

      case mode
      when :recipes
        show_recipe_viewer
        next

      when :draft
        player_deck = Draft.new(cards).start

      when :prebuilt
        player_deck = load_deck(player_deck_file, cards)

      when :choose_player_deck
        chosen = Menu.respond_to?(:choose_deck) ? Menu.choose_deck : nil
        if chosen
          player_deck_file = chosen
          puts "\nSelected player deck: #{chosen}".light_green
        end
        next

      when :choose_opponent_deck
        chosen = Menu.respond_to?(:choose_deck) ? Menu.choose_deck : nil
        if chosen
          opponent_deck_file = chosen
          puts "\nSelected opponent deck: #{chosen}".light_red
        end
        next

      when :quit
        puts "\nThanks for playing!".light_blue
        break

      else
        next
      end

      opponent_deck = load_deck(opponent_deck_file, cards)

      begin
        validate_deck!(player_deck)
        validate_deck!(opponent_deck)
      rescue => e
        puts "\nDeck validation error: #{e.message}".red
        puts "Fix your deck files and restart the game.".yellow
        return
      end

      player   = PlayerController.new('You', player_deck)
      opponent = AIController.new('CPU', opponent_deck)

      puts "\nStarting Battle...\n".light_blue
      Battle.new(player, opponent).run

      puts "\nBattle finished.".light_blue
      # loop returns to menu
    end
  end

  private

  # -------------------------
  # CARD + DECK LOADING
  # -------------------------

  def load_cards
    path = File.join(DATA_DIR, 'cards.json')

    unless File.exist?(path)
      puts "ERROR: cards.json not found at #{path}".red
      exit
    end

    begin
      data = JSON.parse(File.read(path))
    rescue => e
      puts "ERROR loading cards.json: #{e.message}".red
      exit
    end

    data.map { |card_hash| Card.from_hash(card_hash) }
  end

  def load_deck(filename, all_cards)
    path = File.join(DATA_DIR, 'decks', filename)

    unless File.exist?(path)
      puts "ERROR: Deck file #{filename} not found.".red
      exit
    end

    begin
      ids = JSON.parse(File.read(path))
    rescue => e
      puts "ERROR loading #{filename}: #{e.message}".red
      exit
    end

    cards_by_id = all_cards.each_with_object({}) { |c, h| h[c.id] = c }

    cards = ids.map do |id|
      card = cards_by_id[id]
      raise "Unknown card id in deck: #{id}" unless card
      card.dup
    end

    Deck.new(cards)
  end

  # -------------------------
  # RECIPE VIEWER
  # -------------------------

  def show_recipe_viewer
    puts "\n=== Fusion Recipe Viewer ===".light_blue

    recipes = Fusion.recipes

    if recipes.empty?
      puts "No recipes found.".yellow
    else
      recipes.each_with_index do |recipe, idx|
        puts "\n#{idx + 1}) #{recipe['result'].to_s.light_green}"
        puts "   Components:"
        recipe['components'].each do |comp|
          match = comp['match']
          value = comp['value']
          puts "     - #{match}: #{value}".light_yellow
        end
      end
    end

    puts "\nPress ENTER to return to the menu...".cyan
    $stdin.gets
  end

  # -------------------------
  # DECK VALIDATION
  # -------------------------

  def validate_deck!(deck)
    raise 'Deck must have exactly 20 cards' unless deck.size == 20

    counts = Hash.new(0)
    deck.cards.each { |c| counts[c.name] += 1 }

    counts.each do |name, count|
      rarity = deck.cards.find { |c| c.name == name }.rarity
      next if rarity == 'legendary'
      raise "Too many copies of #{name} (#{count})" if count > 2
    end
  end
end
