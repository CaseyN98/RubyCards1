# frozen_string_literal: true

require 'colorize'
require_relative 'fusion'

class RecipeViewer
  PAGE_SIZE = 10

  def self.show
    recipes = Fusion.recipes

    if recipes.nil? || recipes.empty?
      puts "\nNo fusion recipes found.".yellow
      puts "Press ENTER to return..."
      $stdin.gets
      return
    end

    index = 0

    loop do
      system('clear') rescue nil
      puts "=== Fusion Recipe Viewer ===".light_blue
      puts "Showing recipes #{index + 1} to #{[index + PAGE_SIZE, recipes.size].min} of #{recipes.size}".light_cyan
      puts

      recipes[index, PAGE_SIZE].each_with_index do |recipe, i|
        puts "#{index + i + 1}) #{recipe['result'].light_green}"
        puts "   Components:"
        recipe['components'].each do |comp|
          puts "     - #{comp['match']}: #{comp['value']}".light_yellow
        end
        puts
      end

      puts "Commands:".light_blue
      puts "  [N] Next page"
      puts "  [P] Previous page"
      puts "  [ENTER] Return to menu"
      print "> "

      input = $stdin.gets&.chomp&.downcase

      case input
      when 'n'
        index += PAGE_SIZE if index + PAGE_SIZE < recipes.size
      when 'p'
        index -= PAGE_SIZE if index > 0
      when '', nil
        return
      end
    end
  end
end
