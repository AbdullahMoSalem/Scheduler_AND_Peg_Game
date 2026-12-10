# Programming Paradigms: Logic & Functional Projects

Two small projects written for a Concepts of Programming Languages course at the German University in Cairo: a constraint-based scheduler in **Prolog** and a board-game engine in **Haskell**.

> Team: [add teammates' names, or remove this line if it was solo work]

---

## 1. TA Proctoring Scheduler (Prolog)

`prolog/proctoring_scheduler.pl`

Assigns teaching assistants to proctor quizzes, respecting each TA's day off and teaching schedule. It uses Prolog's backtracking to search for a valid assignment.

**How it works**

1. `free_schedule/3` builds a timetable of which TAs are free in each of 5 slots for each working day (Saturday–Thursday). A TA is busy if it's their day off or they're teaching in that slot.
2. `assign_quizzes/3` goes through the quizzes and, for each one, picks the required number of TAs from those free at that day and slot.
3. If a quiz can't be covered, Prolog backtracks and tries a different assignment.

**Input format**

```prolog
ta(Name, DayOff)                    % e.g. ta(ahmed, sun)
quiz(Course, Day, Slot, NumTAs)     % e.g. quiz(csen403, mon, 2, 1)
day(Day, [S1, S2, S3, S4, S5])      % teaching schedule: each slot lists the TAs teaching
```

**Example**

```prolog
?- assign_proctors(
       [ta(ahmed, sun), ta(sara, mon)],
       [quiz(csen403, sat, 1, 1)],
       [day(sat, [[sara], [], [], [], []]),
        day(sun, [[], [], [], [], []]),
        day(mon, [[], [], [], [], []]),
        day(tue, [[], [], [], [], []]),
        day(wed, [[], [], [], [], []]),
        day(thu, [[], [], [], [], []])],
       ProctoringSchedule).

ProctoringSchedule = [proctors(quiz(csen403, sat, 1, 1), [ahmed])].
```

Run with [SWI-Prolog](https://www.swi-prolog.org/): `swipl prolog/proctoring_scheduler.pl`.

---

## 2. Peg Board Game (Haskell)

`haskell/PegBoard.hs`

Models a game on the 33-hole cross-shaped board used in peg solitaire. Every peg is black except one white starting peg. A move turns a black peg white if it's next to a white one, and the goal is to make every peg white.

**Key functions**

| Function | Purpose |
|---|---|
| `createBoard :: Position -> Board` | Builds the starting board with one white peg at the given position (rejects invalid positions) |
| `isValidMove :: Move -> Board -> Bool` | Checks the move is on the board, targets a black peg, and that peg is next to a white one |
| `isGoal :: Board -> Bool` | True when no black pegs remain |
| `showPossibleNextStates :: Board -> [State]` | Lists every board reachable in one valid move |

Pegs, colours, moves and states are modelled with algebraic data types (`Peg`, `Color`, `Move`, `State`).

Run with GHC: `ghci haskell/PegBoard.hs`, then for example:

```haskell
isGoal (createBoard (0, 0))
```

---

## Tech

Prolog (backtracking, recursion, list processing) · Haskell (algebraic data types, pattern matching, higher-order functions)
