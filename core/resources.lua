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

resources.sounds = {
    capture = love.audio.newSource("assets/sounds/capture.mp3", 'static');
    move = love.audio.newSource("assets/sounds/move.mp3", 'static')
}

return resources