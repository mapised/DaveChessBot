-- load assets
local settings = require "core.settings"
local resources = require "core.resources"

local interface = {}
interface.game = nil
interface.theme = {
    board = "glass";
    pieces = "cburnett"
}

local function getHoveredSquare()
    local mouseX, mouseY = love.mouse.getPosition()
    local squareSize = love.graphics.getHeight() / 8

    local file = math.floor(mouseX / squareSize)
    local screenRow = math.floor(mouseY / squareSize)
    local rank = 7 - screenRow

    return rank * 8 + file
end

function interface:drawBoard()
    local boardImage = resources.boards[self.theme.board]
    local scale = love.graphics.getHeight() / boardImage:getHeight()

    love.graphics.draw(boardImage, 0, 0, 0, scale, scale)
end

function interface:drawPieces(squares)
    local pieceSize = love.graphics.getHeight() / 8
    local pieceSet = resources.pieces[self.theme.pieces]

    for squareIndex, piece in pairs(squares) do
        local rank = math.floor(squareIndex / 8)
        local file = squareIndex - rank * 8
        local screenRow = 7 - rank
        local image = pieceSet[piece.color][piece.type]

        if image then
            local scale = pieceSize / image:getHeight()
            local isSelected = self.selection == squareIndex

            if isSelected then
                love.graphics.setColor(settings.colors.selected)
                love.graphics.rectangle(
                    "fill",
                    file * pieceSize,
                    screenRow * pieceSize,
                    pieceSize,
                    pieceSize
                )
                love.graphics.setColor(1, 1, 1, 1)
            end

            if not (isSelected and self.dragging) then
                love.graphics.draw(
                    image,
                    file * pieceSize,
                    screenRow * pieceSize,
                    0,
                    scale,
                    scale
                )
            end
        end
    end
end

function interface:draw(game)
    self:drawBoard()
    self:drawPieces(game.squares)

    if self.enabled and self.selection then
        local pieceSize = love.graphics.getHeight() / 8
        local hoveredSquare = getHoveredSquare()
        local legalMoves = self.legalMoves[self.selection]

        if legalMoves then
            for _, targetSquare in pairs(legalMoves) do
                local rank = math.floor(targetSquare / 8)
                local file = targetSquare - rank * 8
                local screenRow = 7 - rank
                local centerX = file * pieceSize + pieceSize / 2
                local centerY = screenRow * pieceSize + pieceSize / 2

                love.graphics.setColor(0, 0, 0, 0.2)

                if game.squares[targetSquare] then
                    love.graphics.circle("line", centerX, centerY, 30)
                else
                    love.graphics.circle("fill", centerX, centerY, 10)
                end

                love.graphics.setColor(1, 1, 1, 1)
            end
        end

        if self.dragging then
            local rank = math.floor(hoveredSquare / 8)
            local file = hoveredSquare - rank * 8
            local screenRow = 7 - rank

            love.graphics.setColor(settings.colors.hovered)
            love.graphics.setLineWidth(4)
            love.graphics.rectangle(
                "line",
                file * pieceSize + 1,
                screenRow * pieceSize + 1,
                pieceSize - 2,
                pieceSize - 2
            )
            love.graphics.setColor(1, 1, 1, 1)

            local piece = game.squares[self.selection]
            if piece then
                local pieceSet = resources.pieces[self.theme.pieces]
                local image = pieceSet[piece.color][piece.type]

                if image then
                    local mouseX, mouseY = love.mouse.getPosition()
                    local scale = pieceSize / image:getHeight()

                    love.graphics.draw(
                        image,
                        mouseX - (pieceSize / 2),
                        mouseY - (pieceSize / 2),
                        0,
                        scale,
                        scale
                    )
                end
            end
        end
    end
end

-- player controls

function interface:startTurn(game)
    self.selection = nil
    self.dragging = false
    self.enabled = true
    self.legalMoves = game:getLegalMoves()
end

function interface:endTurn(game, startSquare, endSquare)
    love.audio.play(resources.sounds.move)
    self.selection = nil
    self.legalMoves = nil
    self.dragging = false
    self.enabled = false

    if game.squares[startSquare] then
        game:movePiece(startSquare, endSquare)
    else
        -- redo
        self:startTurn(game)
    end
end

function interface:mousePressed(game)
    if self.enabled then
        local hoveredSquare = getHoveredSquare()

        if self.selection and not self.dragging then
            local legalMoves = self.legalMoves[self.selection]

            if legalMoves and FIND(legalMoves, hoveredSquare) then
                self:endTurn(game, self.selection, hoveredSquare)
                return
            end
        end

        if game.squares[hoveredSquare] then
            self.selection = hoveredSquare
            self.dragging = true
        end
    end
end

function interface:mouseReleased(game)
    if self.enabled then
        if self.selection and self.dragging then
            local hoveredSquare = getHoveredSquare()
            local legalMoves = self.legalMoves[self.selection]

            if legalMoves and FIND(legalMoves, hoveredSquare) then
                self:endTurn(game, self.selection, hoveredSquare)
                return
            end
        end

        self.dragging = false
    end
end

return interface
