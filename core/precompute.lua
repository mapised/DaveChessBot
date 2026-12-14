DIRECTION_OFFSETS = {8, -8, -1, 1, 7, -7, 9, -9}
KNIGHT_JUMPS = {15, 17, -17, -15, -10, -6, 6, 10}
KNIGHT_MOVES = {}
KING_MOVES = {}
PAWN_CAPTURES_WHITE = {}
PAWN_CAPTURES_BLACK = {}
NUM_SQUARES_TO_EDGE = {}

for file = 0, 7 do
    for rank = 0, 7 do
        local numNorth = 7 - rank;
        local numSouth = rank;
        local numWest = file
        local numEast = 7 - file;
        local squareIndex = rank * 8 + file

        NUM_SQUARES_TO_EDGE[squareIndex] = {
            numNorth;
            numSouth;
            numWest;
            numEast;
            math.min(numNorth, numWest);
            math.min(numSouth, numEast);
            math.min(numNorth, numEast);
            math.min(numSouth, numWest);
        }
    end
end

for squareIndex = 0, 63 do
    local y = math.floor(squareIndex / 8)
    local x = squareIndex - y * 8

    -- calculate the knight jumps
    local knightMoves = {}
    for _, direction in pairs(KNIGHT_JUMPS) do
        local knightJumpSquare = squareIndex + direction
        if knightJumpSquare >= 0 and knightJumpSquare < 64 then
            local knightSquareY = math.floor(knightJumpSquare / 8)
            local knightSquareX = knightJumpSquare - knightSquareY * 8
            -- make sure knights moved a max of 2 squares on the x and y axis. (prevent wrapping around side of board)
            
            if math.max(math.abs(x - knightSquareX), math.abs(y - knightSquareY)) <= 2 then
                table.insert(knightMoves, knightJumpSquare)
            end
        end
    end
    KNIGHT_MOVES[squareIndex] = knightMoves

    local kingMoves = {}
    for _, direction in pairs(DIRECTION_OFFSETS) do
        local kingMoveSquare = squareIndex + direction
        if kingMoveSquare >= 0 and kingMoveSquare < 64 then
            local kingSquareY = math.floor(kingMoveSquare / 8)
            local kingSquareX = kingMoveSquare - kingSquareY * 8
            -- make sure knights moved a max of 2 squares on the x and y axis. (prevent wrapping around side of board)
            
            if math.max(math.abs(x - kingSquareX), math.abs(y - kingSquareY)) <= 1 then
                table.insert(kingMoves, kingMoveSquare)
            end
        end
    end
    --printTable(kingMoves)
    KING_MOVES[squareIndex] = kingMoves

    -- pawn captures precompute
    local pawnCapturesWhite = {}
    local pawnCapturesBlack = {}
    if (x > 0) then
        if (y < 7) then
            table.insert(pawnCapturesWhite, squareIndex + 7)
        end
        if (y > 0) then
            table.insert(pawnCapturesBlack, squareIndex - 9)
        end
    end
    if (x < 7) then
        if (y < 7) then
            table.insert(pawnCapturesWhite, squareIndex + 9)
        end
        if (y > 0) then
            table.insert(pawnCapturesBlack, squareIndex - 7)
        end
    end
    PAWN_CAPTURES_WHITE[squareIndex] = pawnCapturesWhite
    PAWN_CAPTURES_BLACK[squareIndex] = pawnCapturesBlack
end
