local PIECE_VALUE = {
    [PIECE.PAWN] = 100,
    [PIECE.KNIGHT] = 320,
    [PIECE.BISHOP] = 330,
    [PIECE.ROOK] = 500,
    [PIECE.QUEEN] = 900,
    [PIECE.KING] = 0,
} 

-- used to determine game phase (opening, middle, end)
-- credit: https://talkchess.com/viewtopic.php?t=77546
local PHASE_WEIGHT = {
    [PIECE.PAWN] = 0,
    [PIECE.KNIGHT] = 1,
    [PIECE.BISHOP] = 1,
    [PIECE.ROOK] = 2,
    [PIECE.QUEEN] = 4,
    [PIECE.KING] = 0,
}

local MATE = 100000
local OPENING_VALUES, MIDDLEGAME_VALUES, ENDGAME_VALUES = unpack(require "core.pst")

local function enemyOf(color)
    if color == COLOR.WHITE then
        return COLOR.BLACK
    end
    return COLOR.WHITE
end

local function pstSquare(square, color)
    if color == COLOR.WHITE then
        return square + 1
    end

    local file = square % 8
    local rank = math.floor(square / 8)
    return (7 - rank) * 8 + file + 1
end

-- credit: https://talkchess.com/viewtopic.php?t=77546
local function getGamePhase(game)
    local phase = 0

    for _, piece in pairs(game.squares) do
        phase = phase + PHASE_WEIGHT[piece.type]
    end

    return phase
end

local function clamp(value, min, max)
    if value < min then return min end
    if value > max then return max end
    return value
end

local function GetPositionBonus(piece, openingWeight, middlegameWeight, endgameWeight)
    local square = pstSquare(piece.square, piece.color)
    local pieceType = piece.type

    local blend = OPENING_VALUES[pieceType][square] * openingWeight
        + MIDDLEGAME_VALUES[pieceType][square] * middlegameWeight
        + ENDGAME_VALUES[pieceType][square] * endgameWeight

    return math.floor(blend / 8)
end

local function evaluate(game)
    local phase = getGamePhase(game)
    local openingWeight = clamp(phase - 16, 0, 8)
    local endgameWeight = clamp(12 - phase, 0, 8)
    local middlegameWeight = 8 - openingWeight - endgameWeight
    local score = 0

    for _, piece in pairs(game.squares) do
        local value = PIECE_VALUE[piece.type] + GetPositionBonus(piece, openingWeight, middlegameWeight, endgameWeight)

        if piece.color == game.turn then
            score = score + value
        else
            score = score - value
        end
    end

    return score
end

-- order legal moves so that moves involving captures come first
local function orderMoves(game, moves)
    local list = {}

    for startSquare, moves in pairs(moves) do
        local piece = game.squares[startSquare]
        for _, endSquare in ipairs(moves) do
            local capturedPiece = game.squares[endSquare]

            if capturedPiece then
                -- higher priority
                -- i honestly dont know if this is the correct way to do this
                local score = 1000000 + PIECE_VALUE[capturedPiece.type] * 10 - PIECE_VALUE[piece.type]
                table.insert(list, {startSquare, endSquare, score}) 
            else
                table.insert(list, {startSquare, endSquare, 0})
            end
        end
    end
    
    table.sort(list, function(a, b)
        return a[3] > b[3] 
    end)

    return list
end


local function negamax(game, depth, alpha, beta, ply)
    if depth == 0 then
        return evaluate(game)
    end

    local legalMoves = orderMoves(game, game:getLegalMoves())

    if not next(legalMoves) then -- we ran out of moves on this turn?
        local kingSquare = game:findPiece(PIECE.KING, game.turn)
        if game:isAttacking(enemyOf(game.turn), kingSquare) then
            return -MATE + ply -- the ply is just the number of moves.
            -- i saw this on a blog
            -- basically if all moves end in a checkmate we just want to delay it as much as possible
        else
            -- stalemate, perfectly equal score
            return 0
        end
    end

    local bestScore = -math.huge

    for _, m in pairs(legalMoves) do
        local startSquare, endSquare = unpack(m)

        do
            local move = game:makeMove(startSquare, endSquare, true)
            local score = -negamax(game, depth - 1, -beta, -alpha, ply + 1)
            game:unmakeMove(move)

            if score > bestScore then
                bestScore = score
            end
            if score > alpha then
                alpha = score
            end
            if alpha >= beta then
                break
            end 
        end
    end

    return bestScore
end

return function(game, depth)
    local bestMove = nil
    local bestScore = -math.huge
    local alpha, beta = -math.huge, math.huge

    for _, m in pairs(orderMoves(game, game:getLegalMoves())) do
        local startSquare, endSquare = unpack(m)
        
        do
            -- we make moves on the board, score them based on a hand-made evaluator and then unmake it.
            local move = game:makeMove(startSquare, endSquare, true)
            local score = -negamax(game, depth - 1, -beta, -alpha, 1)
            game:unmakeMove(move)

            if score > bestScore then
                bestScore = score
                bestMove = move
            end

            if score > alpha then
                alpha = score
            end 
        end
    end

    if bestMove then
        return bestMove.startSquare, bestMove.endSquare, bestScore
    end
end