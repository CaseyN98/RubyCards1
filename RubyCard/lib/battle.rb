# frozen_string_literal: true

class Battle
  MAX_NO_DEATH_TURNS = 7

  def initialize(player, opponent)
    @player = player
    @opponent = opponent
    @turn_count = 0
    @turns_since_death = 0
  end

  def run
    loop do
      break if check_end_conditions

      @turn_count += 1
      puts "\n=== Turn #{@turn_count} ===".light_blue

      @player.draw_card
      @opponent.draw_card

      puts "\n=== Deck Status ===".light_blue
      puts "Your deck: #{@player.total_remaining} cards remaining".light_green
      puts "Enemy deck: #{@opponent.total_remaining} cards remaining".light_red

      player_action   = @player.choose_action
      opponent_action = @opponent.choose_action

      pcard = player_action[:card]
      ecard = opponent_action[:card]

      # Apply effects BEFORE battle
      apply_effects(pcard, @opponent)
      apply_effects(ecard, @player)

      # Resolve battle
      resolve_battle(pcard, ecard)

      # Summary
      print_round_summary(pcard, ecard)

      # Clear field
      @player.field_card   = nil
      @opponent.field_card = nil

      break if check_end_conditions
    end
  end

  private

  # ---------------------------------------------------------
  # FLEXIBLE, NUMBER-AWARE EFFECT ENGINE WITH LOGGING
  # ---------------------------------------------------------

  def apply_effects(card, target_player)
    return unless card && card.effect

    text = card.effect.downcase
    text = text.gsub(/fusion of.*?\./, "") # remove fusion text

    number = extract_number(text)
    log = []  # collect effect messages

    # IMMUNITY
    if text.include?("immune")
      card.instance_variable_set(:@immune, true)
      log << "#{card.name} becomes immune to debuffs."
    end

    # AVOID BATTLE
    if text.include?("avoid battle") || text.include?("20%")
      if rand < 0.20
        card.instance_variable_set(:@avoid_battle, true)
        log << "#{card.name} activates avoid battle!"
      else
        log << "#{card.name} attempted avoid battle (failed)."
      end
    end

# DESTROY OPPONENT'S MONSTER
if text.include?("destroy") && text.include?("opponent")
  if target_player.field_card
    if target_player.field_card.instance_variable_get(:@immune)
      log << "#{target_player.field_card.name} resisted destruction (immune)."
    else
      destroyed = target_player.field_card
      target_player.send_to_graveyard(destroyed)
      target_player.field_card = nil
      log << "#{card.name} destroys the opponent's monster (#{destroyed.name})."
    end
  else
    log << "#{card.name} tried to destroy a monster, but the opponent had none."
  end
end

# LOOK AT OPPONENT NEXT DRAW
if text.include?("look at opponent") || text.include?("reveal opponent") || text.include?("see opponent")
  next_card = target_player.peek_next_card
  log << "#{card.name} reveals opponent's next draw: #{next_card.name}"
end

# LOOK AT PLAYER'S NEXT TURN DRAW
if text.include?("look at player") || text.include?("reveal your next draw") || text.include?("see your next draw")
  next_turn_card = @player.deck.cards[1]

  if next_turn_card
    log << "#{card.name} reveals your next turn's draw: #{next_turn_card.name}"
  else
    log << "#{card.name} reveals your next turn's draw: (no card)"
  end
end



    # BURN
    if text.include?("burn")
      if target_player.field_card
        if target_player.field_card.instance_variable_get(:@immune)
          log << "#{target_player.field_card.name} resisted burn (immune)."
        else
          target_player.field_card.defense -= 5
          log << "#{card.name} burns the enemy (-5 DEF)."
        end
      end
    end

    # FREEZE
    if text.include?("freeze")
      if target_player.field_card
        if target_player.field_card.instance_variable_get(:@immune)
          log << "#{target_player.field_card.name} resisted freeze (immune)."
        else
          target_player.field_card.attack -= -8
          log << "#{card.name} freezes the enemy (-8 ATK)."
        end
      end
    end

    # ENEMY LOSES X ATK
    if text.include?("enemy loses") || text.include?("opponent loses")
      if number && target_player.field_card
        if target_player.field_card.instance_variable_get(:@immune)
          log << "#{target_player.field_card.name} resisted ATK reduction (immune)."
        else
          target_player.field_card.attack -= number
          log << "#{card.name} reduces enemy ATK by #{number}."
        end
      end
    end

    # GAINS +X ATK WHEN PLAYED
    if text.include?("gains +") && text.include?("when played")
      if number
        card.attack += number
        log << "#{card.name} gains +#{number} ATK (on play)."
      end
    end

    # GAINS +X ATK EACH TURN
    if text.include?("each turn") || text.include?("grows stronger")
      if number
        card.attack += number
        log << "#{card.name} grows stronger (+#{number} ATK)."
      end
    end

    # PRINT EFFECT LOG
    unless log.empty?
      puts "\n--- #{card.name} Effects ---".light_magenta
      log.each { |line| puts "• #{line}".light_white }
      puts "---------------------------\n".light_magenta
    end
  end

  # Extracts ANY number from effect text
  def extract_number(text)
    text.scan(/\d+/).first&.to_i
  end

  # ---------------------------------------------------------
  # BATTLE RESOLUTION
  # ---------------------------------------------------------

def resolve_battle(player_card, enemy_card)
  if player_card&.instance_variable_get(:@avoid_battle)
    puts "#{player_card.name} avoids the battle!".light_magenta
    return
  end

  if enemy_card&.instance_variable_get(:@avoid_battle)
    puts "#{enemy_card.name} avoids the battle!".light_magenta
    return
  end

  if player_card.nil? || enemy_card.nil?
    return handle_empty_field(player_card, enemy_card)
  end

  if player_card.attack >= enemy_card.defense && enemy_card.attack < player_card.defense
    @opponent.send_to_graveyard(enemy_card)
    @player.return_to_hand(player_card)
    @turns_since_death = 0
    puts "You win the round!".green

  elsif enemy_card.attack >= player_card.defense && player_card.attack < enemy_card.defense
    @player.send_to_graveyard(player_card)
    @opponent.return_to_hand(enemy_card)
    @turns_since_death = 0
    puts "Enemy wins the round!".red

  else
    @player.send_to_graveyard(player_card)
    @opponent.send_to_graveyard(enemy_card)
    @turns_since_death = 0
    puts "Tie — both cards destroyed.".yellow
  end
end

  def handle_empty_field(player_card, enemy_card)
    if player_card && !enemy_card
      @player.return_to_hand(player_card)
      puts "Enemy had no monster — you win the round!".green
      @turns_since_death = 0

    elsif enemy_card && !player_card
      @opponent.return_to_graveyard(enemy_card)
      puts "You had no monster — enemy wins the round!".red
      @turns_since_death = 0

    else
      puts "Both fields empty — nothing happens.".yellow
    end
  end

  # ---------------------------------------------------------
  # ROUND SUMMARY
  # ---------------------------------------------------------

  def print_round_summary(player_card, enemy_card)
    puts "\n=== Round Summary ===".light_blue

    puts "You played: #{player_card ? player_card.to_s.light_green : 'Nothing'}"
    puts "CPU played: #{enemy_card ? enemy_card.to_s.light_red : 'Nothing'}"

    if player_card && enemy_card
      puts "Your ATK: #{player_card.attack} | Enemy DEF: #{enemy_card.defense}".light_green
      puts "Enemy ATK: #{enemy_card.attack} | Your DEF: #{player_card.defense}".light_red
    end

    puts
  end

  # ---------------------------------------------------------
  # END CONDITIONS
  # ---------------------------------------------------------

  def check_end_conditions
    if @player.total_remaining <= 0 && @opponent.total_remaining <= 0
      puts "\nBoth players ran out of cards. It's a draw!".yellow
      return true
    elsif @player.total_remaining <= 0
      puts "\nYou ran out of cards. You lose!".light_red
      return true
    elsif @opponent.total_remaining <= 0
      puts "\nCPU ran out of cards. You win!".light_green
      return true
    end

    @turns_since_death += 1
    if @turns_since_death >= MAX_NO_DEATH_TURNS
      puts "\nNo monsters died for #{MAX_NO_DEATH_TURNS} turns. The duel is a draw!".yellow
      return true
    end

    false
  end
end
