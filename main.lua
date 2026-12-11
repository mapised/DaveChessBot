local globals = require "core.globals"
local chess = require "core.chess"
local renderer = require "core.renderer"

local game = nil

function love.load()
    game = chess.new()
    game:loadFen("rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR")
end

function love.draw()
    renderer:draw(game)
end