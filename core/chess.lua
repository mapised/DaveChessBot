require "core.precompute"
local interface = require "core.interface"

local function fileOf(square) return square % 8 end
local function rankOf(square) return math.floor(square / 8) end

local function enemyOf(color)
    if color == COLOR.WHITE then
        return COLOR.BLACK
    end
    return COLOR.WHITE
end

local chess = {}
chess.__index = chess

function chess.new()
    local self = setmetatable({}, chess)

    self.squares = {}
    self.history = {}
    self.turn = COLOR.WHITE

    return self
end

function chess:newPiece(pieceSquare, pieceType, pieceColor)
    local piece = {
        type = pieceType;
        color = pieceColor;
        square = pieceSquare;
    }

    self.squares[pieceSquare] = piece
    return piece
end

function chess:movePiece(startSquare, endSquare)
    local piece = self.squares[startSquare]

    piece.square = endSquare
    self.squares[endSquare] = piece
    self.squares[startSquare] = nil

    self.turn = enemyOf(self.turn)
    if false and self.turn == COLOR.BLACK then
        local legalMoves = self:getLegalMoves()
        local moves = {}

        for fromSquare, targets in pairs(legalMoves) do
            for _, toSquare in ipairs(targets) do
                moves[#moves + 1] = {
                    from = fromSquare,
                    to = toSquare
                }
            end
        end

        if #moves == 0 then
            return nil
        end

        local move = moves[math.random(#moves)]
        self:movePiece(move.from, move.to)
    else
        interface:startTurn(self)
    end
end

function chess:loadFen(fen)
    local file, rank = 0, 7

    -- loop through each character in FEN notation
    -- in FEN, piece color is denoted by it's casing, and "/" refers to a new rank
    for char in fen:gmatch(".") do
        if char == "/" then
            file = 0
            rank = rank - 1
        else
            if type(tonumber(char)) == "number" then
                file = file + tonumber(char)
            else
                local pieceColor = string.match(char, "%u") and COLOR.WHITE or COLOR.BLACK
                local pieceType = PIECE_SYMBOLS[string.lower(char)]
                self:newPiece(rank * 8 + file, pieceType, pieceColor)
                file = file + 1
            end
        end
    end
end

-- move generation

function chess:step(moves, piece, offsets) 
    for _, targetSquare in pairs(offsets[piece.square]) do
        local target = self.squares[targetSquare]

        if target == nil or target.color ~= piece.color then
            table.insert(moves, targetSquare)
        end
    end
end

function chess:slide(moves, piece, startIndex, endIndex)
    for directionIndex = startIndex, endIndex do
        local direction = DIRECTION_OFFSETS[directionIndex]
     
        for distance = 1, NUM_SQUARES_TO_EDGE[piece.square][directionIndex] do
            local targetSquare = piece.square + (direction * distance)
            local target = self.squares[targetSquare]
            if target == nil then
                table.insert(moves, targetSquare)
            elseif target.color ~= piece.color then
                table.insert(moves, targetSquare)
                break
            else
                break
            end
        end
    end
end

function chess:pawn(moves, piece)
    local white = (piece.color == COLOR.WHITE)
    local direction = white and 8 or -8
    local startRank = white and 1 or 6
    local targetSquare = piece.square + direction

    if targetSquare >= 0 and targetSquare < 64 and (not self.squares[targetSquare]) then
        table.insert(moves, targetSquare)

        if rankOf(piece.square) == startRank and (not self.squares[targetSquare + direction]) then
            table.insert(moves, targetSquare + direction)
        end
    end

    for _, targetSquare in pairs(white and PAWN_CAPTURES_BLACK[piece.square] or PAWN_CAPTURES_WHITE[piece.square]) do
        local target = self.squares[targetSquare]
        if target and target.color ~= piece.color then
            table.insert(moves, targetSquare)
        end
    end
end

function chess:getMoves(piece)
    local moves = {}

    if piece.type == PIECE.PAWN then
        self:pawn(moves, piece)
    elseif piece.type == PIECE.ROOK then
        self:slide(moves, piece, 1, 4)
    elseif piece.type == PIECE.KNIGHT then
        self:step(moves, piece, KNIGHT_MOVES)
    elseif piece.type == PIECE.BISHOP then
        self:slide(moves, piece, 5, 8)
    elseif piece.type == PIECE.QUEEN then
        self:slide(moves, piece, 1, 8)
    elseif piece.type == PIECE.KING then
        self:step(moves, piece, KING_MOVES)
    end

    return moves
end

function chess:getLegalMoves()
    local legalMoves = {}

    for pieceSquare, piece in pairs(self.squares) do
        if piece.color == self.turn then
            local moves = self:getMoves(piece)
            -- TODO check if in check.
            if next(moves) then
                legalMoves[pieceSquare] = moves
            end
        end
    end

    return legalMoves
end

return chess