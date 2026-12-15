local globals = require "core.globals"
local chess = require "core.chess"
local search = require "core.engine"
local interface = require "core.interface"

local game = nil
local turn = COLOR.WHITE

function love.load()
    game = chess.new()

    do
        game:loadFen("rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR")
    end
    interface:startTurn(game)
end

function love.draw()
    if game then
        interface:draw(game)
    end
end

local searchPending = false

function love.update()
    if game then
        if turn ~= game.turn then
            turn = game.turn

            if game.turn == COLOR.WHITE then
                interface:startTurn(game)
            else
                searchPending = true
                return -- wait until the next frame
            end
        end

        if searchPending then
            searchPending = false
            local startSquare, endSquare = search(game, 5)
            if startSquare and endSquare then
                game:makeMove(startSquare, endSquare)
            end
        end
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