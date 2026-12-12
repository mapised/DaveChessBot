-- load assets
local settings = require "core.settings"
local resources = require "core.resources"
--

local interface = {}
interface.dragging = false
interface.game = nil
interface.theme = {
    board = "glass";
    pieces = "gameroom"
}

local function getHoveredSquare()
    local mX, mY = love.mouse.getPosition()
    local squareSize = love.graphics.getHeight() / 8
    local rank, file = (math.floor(mX / squareSize)), (math.floor(mY / squareSize))
    return (file * 8) + rank
end

function interface:drawBoard()
    local boardImage = resources.boards[self.theme.board]
    local scale = love.graphics.getHeight() / boardImage:getHeight()

    do
        love.graphics.draw(resources.boards[self.theme.board], 0, 0, 0, scale, scale)
    end
end

function interface:drawPieces(squares)
    local pieceSize = love.graphics.getHeight() / 8
    local pieceSet = resources.pieces[self.theme.pieces]

    for squareIndex, piece in pairs(squares) do
        local y = math.floor(squareIndex / 8)
        local x = squareIndex - y * 8
        local image = pieceSet[piece.color][piece.type]

        if image then
            local scale = pieceSize / image:getHeight()

            if self.selection == squareIndex then
                -- this square is being selected!
                love.graphics.setColor(settings.colors.selected)
                love.graphics.rectangle("fill", x * pieceSize, y * pieceSize, pieceSize, pieceSize)
                love.graphics.setColor(1, 1, 1, 1)

                if self.dragging then
                    goto continue
                end
            end

            love.graphics.draw(image, x * pieceSize, y * pieceSize, 0, scale, scale)
        end

        ::continue::
    end
end

function interface:draw(game)
    self:drawBoard()
    self:drawPieces(game.squares)

    if self.selection then
        local pieceSize = love.graphics.getHeight() / 8
        local hoveredSquare = getHoveredSquare()

        if self.legalMoves[self.selection] then
            for _, targetSquare in pairs(self.legalMoves[self.selection]) do
                local y = math.floor(targetSquare / 8)
                local x = targetSquare - y * 8
                love.graphics.setColor(0, 0, 0, 0.3)
                love.graphics.circle("fill", x * pieceSize + pieceSize/2, y * pieceSize + pieceSize/2, 10)
                love.graphics.setColor(1, 1, 1, 1)
            end
        end
            

        if self.dragging then
            -- draw hovered square
            local y = math.floor(hoveredSquare / 8)
            local x = hoveredSquare - y * 8
            love.graphics.setColor(settings.colors.hovered)
            love.graphics.setLineWidth(4)
            love.graphics.rectangle("line", x * pieceSize + 1, y * pieceSize + 1, pieceSize - 2, pieceSize - 2)
            love.graphics.setColor(1, 1, 1, 1)

            -- draw dragged piece
            local piece = game.squares[self.selection]
            if piece then
                local pieceSet = resources.pieces[self.theme.pieces]
                local image = pieceSet[piece.color][piece.type]
                if image then
                    local mX, mY = love.mouse.getPosition()
                    local scale = pieceSize / image:getHeight()
                    love.graphics.draw(image, mX, mY, 0, scale, scale, pieceSize, pieceSize)
                end
            end
        end

        -- drag the piece to the mouse's cursor
    end
end

-- player controls

function interface:startTurn(game)
    self.selection = nil
    self.legalMoves = game:getLegalMoves()
end

function interface:mousePressed(game)
    local hoveredSquare = getHoveredSquare()

    if game.squares[hoveredSquare] then
        self.selection = hoveredSquare
        self.dragging = true
    end
end


function interface:mouseReleased(game)
    self.dragging = false
    love.mouse.setGrabbed(false)
end

return interface