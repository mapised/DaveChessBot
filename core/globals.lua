PIECE = {
    PAWN = 1;
    ROOK = 2;
    KNIGHT = 3;
    BISHOP = 4;
    QUEEN = 5;
    KING = 6;
}

PIECE_SYMBOLS = {
    p = PIECE.PAWN;
    r = PIECE.ROOK;
    n = PIECE.KNIGHT;
    b = PIECE.BISHOP;
    q = PIECE.QUEEN;
    k = PIECE.KING;
}

OUTCOME = {
    CHECKMATE = 1;
    STALEMATE = 2;
    TIME = 3;
}

COLOR = {
    NONE = 0;
    WHITE = 1;
    BLACK = 2;
}

CASTLE = {
    KINGSIDE = 1;
    QUEENSIDE = 2;
}

PIECE_VALUE = {
    [PIECE.PAWN] = 100,
    [PIECE.KNIGHT] = 320,
    [PIECE.BISHOP] = 330,
    [PIECE.ROOK] = 500,
    [PIECE.QUEEN] = 900,
    [PIECE.KING] = 0,
} 

MATE = 100000

function FIND(tbl, target)
    for i = 1, #tbl do
        if tbl[i] == target then
            return i -- Returns the index where the value was found
        end
    end
    return nil -- Returns nil if not found
end

function fileOf(square) 
    return square % 8 
end

function rankOf(square) 
    return math.floor(square / 8)
end

function enemyOf(color)
    if color == COLOR.WHITE then
        return COLOR.BLACK
    end
    return COLOR.WHITE
end
