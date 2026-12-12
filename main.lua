local globals = require "core.globals"
local chess = require "core.chess"
local interface = require "core.interface"

local game = nil

function love.load()
    game = chess.new()
    do
        game:loadFen("r1bqkr2/pp1pn2p/2p3p1/3BQ3/2Np4/8/PPP2PPP/R3R1K1")
    end
    interface:startTurn(game)
end

function love.draw()
    if game then
        interface:draw(game)
    end
end

function love.mousepressed()
    if game then
        interface:mousePressed(game)
    end
end

function love.mousereleased()
    if game then
        interface:mouseReleased(game)
    end
end