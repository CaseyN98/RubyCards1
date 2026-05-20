# frozen_string_literal: true

require 'json'
require 'colorize'

$LOAD_PATH.unshift(File.join(__dir__, 'lib'))

require 'game'

Game.new.start
