# frozen_string_literal: true

require_relative 'draft'

class Menu
  def self.show_title
    puts '=============================='.light_blue
    puts '   Ruby CLI Fusion Card Game  '.light_green
    puts '=============================='.light_blue
    puts '5‑card hands, 20‑card decks, fusion up to 3 cards.'.yellow
    puts 'Max stats around 50 for balance.'.yellow
    puts
  end

  # ---------------------------------------------------------
  # DECK SELECTION MENU
  # ---------------------------------------------------------
  def self.choose_deck
    deck_dir = File.join(__dir__, "..", "data", "decks")
    files = Dir.children(deck_dir).select { |f| f.end_with?(".json") }

    puts "\n=== Choose a Deck ===".light_blue
    files.each_with_index do |file, idx|
      puts "#{idx + 1}) #{file}"
    end

    print "> "
    choice = $stdin.gets&.to_i

    return nil unless choice && choice.between?(1, files.size)
    files[choice - 1]
  end

  # ---------------------------------------------------------
  # MAIN MENU
  # ---------------------------------------------------------
  def self.show_main_menu(cards)
    puts "\n=== Main Menu ===".light_blue
    puts "1) Play with Prebuilt Deck"
    puts "2) Draft a Deck"
    puts "3) Choose Player Deck"
    puts "4) Choose Opponent Deck"
    puts "5) View Fusion Recipes"
    puts "6) Quit"
    print "> "

    case $stdin.gets&.chomp
    when "1" then :prebuilt
    when "2" then :draft
    when "3" then :choose_player_deck
    when "4" then :choose_opponent_deck
    when "5" then :recipes
    when "6" then :quit
    else
      puts "Invalid choice.".red
      show_main_menu(cards)
    end
  end
end
