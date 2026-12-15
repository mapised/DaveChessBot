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

-- table find function
function FIND(tbl, target)
    for i = 1, #tbl do
        if tbl[i] == target then
            return i -- Returns the index where the value was found
        end
    end
    return nil -- Returns nil if not found
end