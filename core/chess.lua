require "core.precompute"
local resources = require "core.resources"

local chess = {}
chess.__index = chess

local function fileOf(square) 
    return square % 8 
end

local function rankOf(square) 
    return math.floor(square / 8)
end

local function enemyOf(color)
    if color == COLOR.WHITE then
        return COLOR.BLACK
    end
    return COLOR.WHITE
end


function chess.new()
    local self = setmetatable({}, chess)

    self.squares = {}
    self.history = {}
    self.turn = COLOR.WHITE
    self.castling = {
        [COLOR.WHITE] = {
            [CASTLE.KINGSIDE] = true;
            [CASTLE.QUEENSIDE] = true;
        },
        [COLOR.BLACK] = {
            [CASTLE.KINGSIDE] = true;
            [CASTLE.QUEENSIDE] = true;
        },
    }

    return self
end

function chess:canCastle(king, side) -- really long code
    local color = king.color
    local homeRank = color == COLOR.WHITE and 0 or 7
    local homeKingSquare = homeRank * 8 + 4

    if king.square ~= homeKingSquare
        or not self.castling[color]
        or not self.castling[color][side] then
        return false
    end

    local rookFile = side == CASTLE.KINGSIDE and 7 or 0
    local rook = self.squares[homeRank * 8 + rookFile]
    if not rook or rook.color ~= color or rook.type ~= PIECE.ROOK then
        return false
    end

    local emptyFiles = side == CASTLE.KINGSIDE and {5, 6} or {1, 2, 3}
    for _, file in ipairs(emptyFiles) do
        if self.squares[homeRank * 8 + file] then
            return false
        end
    end

    local enemy = enemyOf(color)
    local kingPath = side == CASTLE.KINGSIDE and {4, 5, 6} or {4, 3, 2}
    for _, file in ipairs(kingPath) do
        if self:isAttacking(enemy, homeRank * 8 + file) then
            return false
        end
    end

    return true
end

function chess:clearRookCastingRight(pieceSquare, pieceColor)
    local homeRank = pieceColor == COLOR.WHITE and 0 or 7

    if pieceSquare == homeRank * 8 then
        self.castling[pieceColor][CASTLE.QUEENSIDE] = false
    elseif pieceSquare == homeRank * 8 + 7 then
        self.castling[pieceColor][CASTLE.KINGSIDE] = false
    end
end

function chess:findPiece(pieceType, pieceColor)
    for _, piece in pairs(self.squares) do
       if piece.type == pieceType and piece.color == pieceColor then
            return piece
       end 
    end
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

function chess:makeMove(startSquare, endSquare, simulation) -- TODO make this better please ):
    local piece = self.squares[startSquare]

    local isPawn = piece.type == PIECE.PAWN
    local isCastle = piece.type == PIECE.KING
        and math.abs(endSquare - startSquare) == 2

    local move = {
        startSquare = startSquare;
        endSquare = endSquare;
        piece = piece;
        enPassantSquare = self.enPassantSquare;
        turn = self.turn;
        castling = {
            [COLOR.WHITE] = {
                [CASTLE.KINGSIDE] = self.castling[COLOR.WHITE][CASTLE.KINGSIDE];
                [CASTLE.QUEENSIDE] = self.castling[COLOR.WHITE][CASTLE.QUEENSIDE];
            };
            [COLOR.BLACK] = {
                [CASTLE.KINGSIDE] = self.castling[COLOR.BLACK][CASTLE.KINGSIDE];
                [CASTLE.QUEENSIDE] = self.castling[COLOR.BLACK][CASTLE.QUEENSIDE];
            };
        };
    }

    -- we castle now
    if isCastle then
        local side = endSquare > startSquare
            and CASTLE.KINGSIDE or CASTLE.QUEENSIDE

        if self:canCastle(piece, side) then
            local homeRank = piece.color == COLOR.WHITE and 0 or 7
            move.rookFrom = homeRank * 8 + (side == CASTLE.KINGSIDE and 7 or 0)
            move.rookTo = homeRank * 8 + (side == CASTLE.KINGSIDE and 5 or 3)
            move.rook = self.squares[move.rookFrom]
            move.castle = true
        end
    end

    -- captures + en passant for pawns
    local capturedPiece = self.squares[endSquare]

    if isPawn and endSquare == self.enPassantSquare and not capturedPiece then
        capturedPiece = self.squares[endSquare - (piece.color == COLOR.WHITE and 8 or -8)]
    end

    move.capturedPiece = capturedPiece
    self.enPassantSquare = nil

    -- moving kings or rooks removing castling rights 
    if piece.type == PIECE.KING then
        self.castling[piece.color][CASTLE.KINGSIDE] = false
        self.castling[piece.color][CASTLE.QUEENSIDE] = false
    elseif piece.type == PIECE.ROOK then
        self:clearRookCastingRight(startSquare, piece.color)
    end

    -- capturing enemy rook also removes their castling rights
    if capturedPiece and capturedPiece.type == PIECE.ROOK then
        self:clearRookCastingRight(capturedPiece.square, capturedPiece.color)
    end

    if isPawn then -- pawn en passant square + promotion
        if rankOf(endSquare) == 7 or rankOf(endSquare) == 0 then
            move.promotion = true
        end

        if math.abs(endSquare - startSquare) == 16 then
            self.enPassantSquare = (startSquare + endSquare) / 2
        end
    end

    do -- apply move now (hopefully didn't miss anything here)
        if capturedPiece then
            self.squares[capturedPiece.square] = nil
        end

        piece.square = endSquare
        if move.promotion then
            piece.type = PIECE.QUEEN
        end

        if move.castle then
            self.squares[move.rookFrom] = nil
            move.rook.square = move.rookTo
            self.squares[move.rookTo] = move.rook
        end

        self.squares[startSquare] = nil
        self.squares[endSquare] = piece 
    end

    self.turn = enemyOf(piece.color)
    self.history[#self.history + 1] = move

    -- yay sounds
    if not simulation then
        if capturedPiece then
            love.audio.play(resources.sounds.capture)
        else
            love.audio.play(resources.sounds.move)
        end
    end

    return move
end

function chess:unmakeMove(move)
    if not move then
        return
    end

    -- move the piece back
    local piece = move.piece
    piece.square = move.startSquare
    self.squares[move.endSquare] = nil
    self.squares[move.startSquare] = piece

    if move.castle then -- if we castled move our rook back too
        self.squares[move.rookTo] = nil
        move.rook.square = move.rookFrom
        self.squares[move.rookFrom] = move.rook
    end

    if move.promotion then -- revert promotion lol
        piece.type = PIECE.PAWN
    end

    -- take back any captured piece we had
    if move.capturedPiece then
        self.squares[move.capturedPiece.square] = move.capturedPiece
    end

    -- revert variables
    self.turn = move.turn
    self.enPassantSquare = move.enPassantSquare
    self.castling = move.castling

    if self.history[#self.history] == move then
        table.remove(self.history)
    end

    return true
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
    for _, targetSquare in ipairs(offsets[piece.square]) do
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

    for _, targetSquare in ipairs(white and PAWN_CAPTURES_WHITE[piece.square] or PAWN_CAPTURES_BLACK[piece.square]) do
        local target = self.squares[targetSquare]

        if target and target.color ~= piece.color then
            table.insert(moves, targetSquare)
        elseif targetSquare == self.enPassantSquare then
            local capturedPiece = self.squares[targetSquare - direction]

            if capturedPiece
                and capturedPiece.type == PIECE.PAWN
                and capturedPiece.color ~= piece.color then
                table.insert(moves, targetSquare)
            end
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
function chess:isAttacking(color, attackedSquare)
    for pieceSquare, piece in pairs(self.squares) do
        if piece.color == color then
            if piece.type == PIECE.PAWN then
                local white = (color == COLOR.WHITE)

                for _, square in ipairs(white and PAWN_CAPTURES_WHITE[piece.square] or PAWN_CAPTURES_BLACK[piece.square]) do
                    if square == attackedSquare then
                        return true
                    end
                end
            elseif piece.type == PIECE.KNIGHT or piece.type == PIECE.KING then
                for _, square in ipairs(piece.type == PIECE.KNIGHT and KNIGHT_MOVES[pieceSquare] or KING_MOVES[pieceSquare]) do
                    if square == attackedSquare then
                        return true
                    end
                end
            else
                local startIndex, endIndex

                if piece.type == PIECE.ROOK then
                    startIndex, endIndex = 1, 4
                elseif piece.type == PIECE.BISHOP then
                    startIndex, endIndex = 5, 8
                else
                    startIndex, endIndex = 1, 8
                end

                for directionIndex = startIndex, endIndex do
                    local direction = DIRECTION_OFFSETS[directionIndex]

                    for distance = 1, NUM_SQUARES_TO_EDGE[pieceSquare][directionIndex] do
                        local square = pieceSquare + (direction * distance)

                        if square == attackedSquare then
                            return true
                        end

                        if self.squares[square] then
                            break
                        end

                    end
                end
            end
        end
    end


    return false
end

function chess:getLegalMoves()
    local legalMoves = {}
    local kingSquare = self:findPiece(PIECE.KING, self.turn).square

    for startSquare, piece in pairs(self.squares) do
        if piece.color == self.turn then -- this is unperformant but whatever
            local moves = {}

            for _, endSquare in ipairs(self:getMoves(piece)) do
                local move = self:makeMove(startSquare, endSquare, true)

                if not self:isAttacking(self.turn, piece.type == PIECE.KING and endSquare or kingSquare) then
                    table.insert(moves, endSquare)
                end

                self:unmakeMove(move)
            end

            if piece.type == PIECE.KING then
                if self:canCastle(piece, CASTLE.KINGSIDE) then
                    table.insert(moves, piece.square + 2)
                end

                if self:canCastle(piece, CASTLE.QUEENSIDE) then
                    table.insert(moves, piece.square - 2)
                end
            end

            if next(moves) then
                legalMoves[startSquare] = moves
            end
        end
    end
    return legalMoves
end

return chess