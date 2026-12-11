-- load assets
local resources = {
    boards = {};
    pieces = {};
}

for _, file in pairs(love.filesystem.getDirectoryItems("assets/boards")) do
    local boardName = string.gsub(file, "%.png$", "")
    resources.boards[boardName] = love.graphics.newImage("assets/boards/" .. file)
end

for _, file in pairs(love.filesystem.getDirectoryItems("assets/pieces")) do
    resources.pieces[file] = {
        [COLOR.WHITE] = {
            [PIECE.PAWN] = love.graphics.newImage("assets/pieces/" .. file .. "/wp.png");
            [PIECE.ROOK] = love.graphics.newImage("assets/pieces/" .. file .. "/wr.png");
            [PIECE.KNIGHT] = love.graphics.newImage("assets/pieces/" .. file .. "/wn.png");
            [PIECE.BISHOP] = love.graphics.newImage("assets/pieces/" .. file .. "/wb.png");
            [PIECE.QUEEN] = love.graphics.newImage("assets/pieces/" .. file .. "/wq.png");
            [PIECE.KING] = love.graphics.newImage("assets/pieces/" .. file .. "/wk.png");
        };
        [COLOR.BLACK] = {
            [PIECE.PAWN] = love.graphics.newImage("assets/pieces/" .. file .. "/bp.png");
            [PIECE.ROOK] = love.graphics.newImage("assets/pieces/" .. file .. "/br.png");
            [PIECE.KNIGHT] = love.graphics.newImage("assets/pieces/" .. file .. "/bn.png");
            [PIECE.BISHOP] = love.graphics.newImage("assets/pieces/" .. file .. "/bb.png");
            [PIECE.QUEEN] = love.graphics.newImage("assets/pieces/" .. file .. "/bq.png");
            [PIECE.KING] = love.graphics.newImage("assets/pieces/" .. file .. "/bk.png");
        };
    }
end
--

local renderer = {}
renderer.theme = {
    board = "glass";
    pieces = "gameroom"
}

function renderer:drawBoard()
    local boardImage = resources.boards[self.theme.board]
    local scale = love.graphics.getHeight() / boardImage:getHeight()
    love.graphics.draw(resources.boards[self.theme.board], 0, 0, 0, scale, scale)
end

function renderer:drawPieces(squares)
    local pieceSize = love.graphics.getHeight() / 8
    local pieceSet = resources.pieces[self.theme.pieces]

    for squareIndex, piece in pairs(squares) do
        local y = math.floor(squareIndex / 8)
        local x = squareIndex - y * 8

        local image = pieceSet[piece.color][piece.type]

        if image then
            local scale = pieceSize / image:getHeight()
            love.graphics.draw(image, x * pieceSize, (y) * pieceSize, 0, scale, scale)
        end
    end
end

function renderer:draw(game)
    self:drawBoard()
    self:drawPieces(game.squares)
end

return renderer