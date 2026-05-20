# frozen_string_literal: true

class Draft
  PACK_SIZE = 5
  CARDS_NEEDED = 20

  # Rarity weights for pack generation
  RARITY_WEIGHTS = {
    "common" => 70,
    "rare" => 25,
    "epic" => 4,
    "legendary" => 1
  }

  def initialize(all_cards)
    @all_cards = all_cards
    @drafted = []
    @cards_by_rarity = all_cards.group_by(&:rarity)
  end

def start
  puts "\n=== Draft Mode ===".light_blue
  puts "Draft 20 cards to build your deck.\n".light_green
  puts "Press 'V' during pack selection to view your drafted cards.\n".yellow

  while @drafted.size < CARDS_NEEDED
    open_pack
  end

  puts "\nDraft complete! You built a 20‑card deck.\n".light_green

  # SAFETY: ensure exactly 20 cards
  @drafted = @drafted.first(CARDS_NEEDED)

  # SAFETY: ensure all are Card objects
  @drafted.map!(&:dup)

  Deck.new(@drafted)
end

  private

  # Generate a rarity using weighted probability
  def roll_rarity
    roll = rand(1..100)
    cumulative = 0

    RARITY_WEIGHTS.each do |rarity, weight|
      cumulative += weight
      return rarity if roll <= cumulative
    end

    "common"
  end

  # Generate a pack with rarity weighting and no duplicates
def generate_pack
  pack = []

  # Build a filtered pool that excludes cards the player already has 2 copies of
  filtered_by_rarity = {}

  @cards_by_rarity.each do |rarity, cards|
    filtered_by_rarity[rarity] = cards.reject do |card|
      @drafted.count { |d| d.id == card.id } >= 2
    end
  end

  while pack.size < PACK_SIZE
    rarity = roll_rarity
    pool = filtered_by_rarity[rarity]

    # If this rarity has no valid cards left, fallback to any available rarity
    if pool.nil? || pool.empty?
      pool = filtered_by_rarity.values.flatten
      break if pool.empty?
    end

    card = pool.sample
    next if pack.include?(card)

    pack << card
  end

  pack
end


  def open_pack
    pack = generate_pack

    puts "\nNew Pack:".light_yellow
    pack.each_with_index do |card, idx|
      rarity_color = case card.rarity
                     when "common" then :white
                     when "rare" then :cyan
                     when "epic" then :magenta
                     when "legendary" then :yellow
                     end

      puts "#{idx + 1}) #{card.name.send(rarity_color)}  [#{card.type}]  ATK:#{card.attack} DEF:#{card.defense}"
    end

    choice = nil
    until choice
      print "Choose a card (1‑#{PACK_SIZE}) or 'V' to view your deck: "
      input = $stdin.gets&.chomp&.downcase

      if input == "v"
        show_drafted
        next
      end

      num = input.to_i
      if num.between?(1, PACK_SIZE)
        choice = num
      else
        puts "Invalid choice.".red
      end
    end

    selected = pack[choice - 1].dup
    @drafted << selected

    puts "Added #{selected.name.light_green} to your deck."
    puts "Cards drafted: #{@drafted.size}/#{CARDS_NEEDED}".light_blue
  end

  def show_drafted
    puts "\n=== Drafted Cards (#{@drafted.size}/#{CARDS_NEEDED}) ===".light_blue
    @drafted.each_with_index do |card, idx|
      puts "#{idx + 1}) #{card}"
    end
    puts
  end
end
