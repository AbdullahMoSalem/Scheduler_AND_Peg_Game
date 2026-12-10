import Data.List (find)

type Position = (Int,Int)
data Color = W | B deriving (Eq, Show)
data Peg = Peg Position Color deriving (Eq, Show)
data Move = M Position deriving (Eq, Show)
type Board = [Peg]
data State = S Move Board deriving (Eq, Show)
firstPegs :: [(Int, Int)]
firstPegs = [(-3,-1), (-3,0), (-3,1), (-2,-1), (-2,0), (-2,1), (-1,-3), (-1,-2), (-1,-1), (-1,0), (-1,1), (-1,2), (-1,3), (0,-3), (0,-2), (0,-1), (0,0), (0,1), (0,2), (0,3), (1,-3), (1,-2), (1,-1), (1,0), (1,1), (1,2),  (1,3), (2,-1), (2,0), (2,1), (3,-1), (3,0), (3,1)]


createBoard :: Position -> Board
createBoard position@(x, y) =
    if allPos position
        then firstBoard (x, y) 
        else error "Program error: The position is not valid."
    where 
        firstBoard :: Position -> Board
        firstBoard p = [ Peg (i, j) color | (i, j) <- firstPegs, let color = if (i, j) == p then W else B ]

        allPos :: Position -> Bool
        allPos p = p `elem` firstPegs
------------
isBlack :: Color -> Bool
isBlack B = True
isBlack W = False

isWhite :: Color -> Bool
isWhite W = True
isWhite B = False

getColor :: Peg -> Color
getColor (Peg _ color) = color

isValidMove :: Move -> Board -> Bool
isValidMove (M (i, j)) board = isValidPosition && isBlackCell && notAdjacentWhite
  where
    isValidPosition = abs i < 4 && abs j < 4 && (i, j) `notElem` invalidPositions

    isBlackCell = case getPegInfo board (i, j) of
                    Just (Peg _ color) -> isBlack color
                    Nothing -> False
    adjacentPegs :: [Maybe Peg]
    adjacentPegs = [getPegInfo board pos | pos <- adjacentPositions]

    notAdjacentWhite = any (maybe False (isWhite . getColor)) adjacentPegs

    invalidPositions = [(0, 0), (1, 1), (-1, -1), (-1, 1), (1, -1)]

    getPegInfo :: Board -> Position -> Maybe Peg
    getPegInfo [] _ = Nothing
    getPegInfo (peg@(Peg pos _) : ps) p =
        if pos == p
            then Just peg
            else getPegInfo ps p

    verticalPositions :: [Position]
    verticalPositions = [(i, j + dj) | dj <- [-1, 1]]

    horizontalPositions :: [Position]
    horizontalPositions = [(i + di, j) | di <- [-1, 1]]

    adjacentPositions :: [Position]
    adjacentPositions = filter (\(i', j') -> abs (i' - i) + abs (j' - j) == 1) (verticalPositions ++ horizontalPositions)

    

------------

isGoal :: Board -> Bool
isGoal [] = True
isGoal (peg : xs) =
    if isBlack (getColor peg)
        then False
        else isGoal xs

------------

showPossibleNextStates :: Board -> [State]
showPossibleNextStates board =
    if null validMoves
        then error "No Possible States Exist"
        else map (\(peg', move) -> S move (changeC peg' move board)) validMoves
    where
        validMoves = [(peg, M (i, j)) | peg@(Peg (i, j) color) <- board,
                                        color == B,
                                        hasWhiteNext (i, j) board,
                                        isValidMove (M (i, j)) board]

        changeC :: Peg -> Move -> Board -> Board
        changeC (Peg p c) (M pos) board' 
            | pos == positionF (Peg p c) = [Peg pos W | _ <- board']
            | otherwise = board'
                                                                    

        hasWhiteNext :: Position -> Board -> Bool
        hasWhiteNext (i, j) board' =
            any (\(di, dj) -> maybeIsWhitePeg (pegF board' (i + di) (j + dj))) [(0, -1), (0, 1), (1,0), (-1,0)]

        maybeIsWhitePeg :: Maybe Peg -> Bool
        maybeIsWhitePeg (Just (Peg _ color)) = isWhite color
        maybeIsWhitePeg Nothing = False

        pegF :: Board -> Int -> Int -> Maybe Peg
        pegF board i j = find (\(Peg (i', j') _) -> i' == i && j' == j) board

positionF :: Peg -> Position
positionF (Peg pos c) = pos