    local pst = require "core.pst"

    local engine = {}

    local function pstSquare(square, color)
        if color == COLOR.WHITE then
            return square
        end

        local file = square % 8
        local rank = math.floor(square / 8)
        return (7 - rank) * 8 + file
    end

    local function evaluate(game)
        local score = 0

        for _, piece in pairs(game.squares) do
            local square = pstSquare(piece.square, piece.color)
            local value = (PIECE_VALUE[piece.type] or 0) + (pst[piece.type][square] or 0)

            if piece.color == game.turn then
                score = score + value
            else
                score = score - value
            end
        end

        return score
    end


    local function negamax(game, depth, alpha, beta, ply)
        if depth == 0 then
            return evaluate(game)
        end

        local moves = game:getLegalMoves()

        if not next(moves) then -- we ran out of moves on this turn?
            local kingSquare = game:findPiece(PIECE.KING, game.turn)
            if game:isAttacking(enemyOf(game.turn), kingSquare) then
                return -MATE + ply -- the ply is just the number of moves.
                -- i saw this on a blog
                -- basically if all moves end in a checkmate we just want to delay it as much as possible
            else
                return 0
            end
        end

        local bestScore = -math.huge

        for startSquare, moves in pairs(game:getLegalMoves()) do
            for _, endSquare in ipairs(moves) do
                local move = game:makeMove(startSquare, endSquare, true)
                local score = -negamax(game, depth - 1, -beta, -alpha, ply + 1)
                game:unmakeMove(move)

                if score > bestScore then
                    bestScore = score
                end
                if score > alpha then
                    alpha = score
                end
                if alpha >- beta then
                    break
                end
            end
        end

        return bestScore
    end

    function engine:search(game, depth)
        local bestMove = nil
        local bestScore = -math.huge
        local alpha, beta = -math.huge, math.huge

        for startSquare, moves in pairs(game:getLegalMoves()) do
            for _, endSquare in ipairs(moves) do
                -- we make moves on the board, score them based on
                -- a hand-made evaluator and then unmake it.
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

    return engine