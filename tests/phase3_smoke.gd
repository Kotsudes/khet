extends SceneTree

var passed: int = 0
var failures: int = 0


func check(condition: bool, message: String) -> void:
    if condition:
        passed += 1
        print("[PASS] ", message)
    else:
        failures += 1
        print("[FAIL] ", message)


func _initialize() -> void:
    test_variants()
    test_obelisks()
    test_placement()
    test_moves()
    test_fixed_lasers()
    test_classic_laser_impacts()
    test_classic_reflections()
    test_classic_board_validation()
    test_stacking_rules()
    test_unstacking_rules()
    test_classic_swaps()
    test_classic_game_state()
    test_classic_legal_moves()

    print("")
    print("Phase 3 passed: ", passed)
    print("Phase 3 failures: ", failures)

    quit(1 if failures > 0 else 0)


func test_variants() -> void:
    var classic := GameVariant.Edition.KHET_CLASSIC
    var khet_2 := GameVariant.Edition.KHET_2

    check(
        GameVariant.uses_fixed_laser(classic),
        "Classic uses fixed lasers"
    )

    check(
        GameVariant.uses_sphinx(khet_2),
        "Khet 2 uses sphinxes"
    )

    check(
        GameVariant.supports_stacking(classic),
        "Classic supports stacking"
    )

    check(
        not GameVariant.supports_stacking(khet_2),
        "Khet 2 forbids stacking"
    )

    check(
        GameVariant.supports_piece(classic, Piece.Type.OBELISK),
        "Classic supports obelisks"
    )

    check(
        not GameVariant.supports_piece(khet_2, Piece.Type.OBELISK),
        "Khet 2 forbids obelisks"
    )

    check(
        not GameVariant.supports_piece(classic, Piece.Type.SPHINX),
        "Classic forbids sphinxes"
    )

    check(
        not GameVariant.supports_piece(classic, Piece.Type.ANUBIS),
        "Classic forbids anubis"
    )

    check(
        GameVariant.get_piece_count(classic) == 14,
        "Classic inventory"
    )

    check(
        GameVariant.get_piece_count(khet_2) == 13,
        "Khet 2 inventory"
    )


func test_obelisks() -> void:
    var first := Piece.new(
        Piece.Type.OBELISK,
        Piece.Team.SILVER
    )

    var second := Piece.new(
        Piece.Type.OBELISK,
        Piece.Team.SILVER
    )

    var enemy := Piece.new(
        Piece.Type.OBELISK,
        Piece.Team.RED
    )

    check(
        first.can_stack_with(second),
        "Friendly obelisks can stack"
    )

    check(
        not first.can_stack_with(enemy),
        "Enemy obelisks cannot stack"
    )

    check(
        not first.can_stack_with(first),
        "Obelisk cannot stack with itself"
    )

    first.stack_size = 2

    check(first.is_stacked(), "Double obelisk")

    check(first.can_unstack(), "Stack can be separated")

    check(
        not first.can_stack_with(second),
        "Triple stack forbidden"
    )

    var clone := first.copy()

    check(
        clone.stack_size == 2,
        "Copy preserves stack size"
    )

    check(
        clone.absorb_laser_hit(),
        "Double obelisk survives one hit"
    )

    check(
        clone.stack_size == 1,
        "Only top obelisk removed"
    )

    check(
        first.stack_size == 2,
        "Original piece remains unchanged"
    )

    check(
        not clone.absorb_laser_hit(),
        "Single obelisk cannot survive"
    )


func test_placement() -> void:
    var placement := PiecePlacement.new(
        Vector2i(4, 4),
        Piece.Type.OBELISK,
        Piece.Team.SILVER,
        Piece.Facing.NORTH,
        2
    )

    var piece := placement.create_piece()

    check(
        piece.is_stacked(),
        "Placement preserves stack"
    )

    var layout := BoardLayout.new()
    layout.edition = GameVariant.Edition.KHET_CLASSIC

    layout.placements.append(placement)

    check(
        layout.get_piece_count(
            Piece.Team.SILVER,
            Piece.Type.OBELISK
        ) == 2,
        "Stack counts as two physical pieces"
    )


func test_moves() -> void:
    var origin := Vector2i(4, 4)
    var destination := Vector2i(5, 4)

    var stack := Move.stack(origin, destination)
    var unstack := Move.unstack(origin, destination)

    check(
        stack.kind == Move.Kind.STACK,
        "Stack move"
    )

    check(
        unstack.kind == Move.Kind.UNSTACK,
        "Unstack move"
    )

    check(
        stack.copy().kind == Move.Kind.STACK,
        "Stack move copy"
    )

    check(
        unstack.copy().kind == Move.Kind.UNSTACK,
        "Unstack move copy"
    )

    check(
        unstack.origin == origin
        and unstack.destination == destination,
        "Unstack coordinates"
    )

func test_fixed_lasers() -> void:
    var board := Board.new()
    var edition := GameVariant.Edition.KHET_CLASSIC

    var silver := LaserEngine.fire(
        board,
        Piece.Team.SILVER,
        edition
    )

    check(
        silver.reason == LaserEngine.StopReason.OUT_OF_BOARD,
        "Silver fixed laser exits board"
    )

    check(
        silver.path.front() == Vector2i(9, -1),
        "Silver fixed laser origin"
    )

    check(
        silver.path[1] == Vector2i(9, 0),
        "Silver enters first square"
    )

    check(
        silver.path.back() == Vector2i(9, 8),
        "Silver fixed laser exit"
    )

    var red := LaserEngine.fire(
        board,
        Piece.Team.RED,
        edition
    )

    check(
        red.reason == LaserEngine.StopReason.OUT_OF_BOARD,
        "Red fixed laser exits board"
    )

    check(
        red.path.front() == Vector2i(0, 8),
        "Red fixed laser origin"
    )

    check(
        red.path[1] == Vector2i(0, 7),
        "Red enters first square"
    )

    check(
        red.path.back() == Vector2i(0, -1),
        "Red fixed laser exit"
    )

    var khet_2 := LaserEngine.fire(
        board,
        Piece.Team.SILVER
    )

    check(
        khet_2.reason == LaserEngine.StopReason.NO_SPHINX,
        "Khet 2 still requires a sphinx"
    )

func test_classic_laser_impacts() -> void:
    var board := Board.new()
    var edition := GameVariant.Edition.KHET_CLASSIC
    var position := Vector2i(9, 3)

    var obelisk := Piece.new(
        Piece.Type.OBELISK,
        Piece.Team.SILVER,
        Piece.Facing.NORTH,
        2
    )

    board.place_piece(position, obelisk)

    var result := LaserEngine.fire(
        board,
        Piece.Team.SILVER,
        edition
    )

    check(
        result.reason == LaserEngine.StopReason.DESTROYED,
        "Laser hits stacked obelisk"
    )

    check(
        result.destroyed_position == position,
        "Correct obelisk impact position"
    )

    check(
        obelisk.stack_size == 2,
        "Laser simulation does not modify stack"
    )

    var state := GameState.new(board, edition)
    state.last_laser = result

    state._resolve_laser()

    check(
        board.get_piece(position) != null,
        "Bottom obelisk survives"
    )

    check(
        obelisk.stack_size == 1,
        "Upper obelisk removed"
    )

    state.last_laser = LaserEngine.fire(
        board,
        Piece.Team.SILVER,
        edition
    )

    state._resolve_laser()

    check(
        board.get_piece(position) == null,
        "Second hit destroys remaining obelisk"
    )

func test_classic_reflections() -> void:
    var board := Board.new()
    var edition := GameVariant.Edition.KHET_CLASSIC

    board.place_piece(
        Vector2i(9, 2),
        Piece.new(
            Piece.Type.SCARAB,
            Piece.Team.SILVER,
            Piece.Facing.WEST
        )
    )

    var result := LaserEngine.fire(
        board,
        Piece.Team.SILVER,
        edition
    )

    check(
        result.path.has(Vector2i(8, 2)),
        "Djed reflects laser to the west"
    )

    check(
        result.reason == LaserEngine.StopReason.OUT_OF_BOARD,
        "Reflected laser exits board"
    )

    # The first square is playable in Khet 1.0.
    board.clear()

    board.place_piece(
        Vector2i(9, 0),
        Piece.new(
            Piece.Type.OBELISK,
            Piece.Team.SILVER
        )
    )

    result = LaserEngine.fire(
        board,
        Piece.Team.SILVER,
        edition
    )

    check(
        result.destroyed_position == Vector2i(9, 0),
        "Laser can hit first square"
    )


func create_classic_test_board() -> Board:
    var board := Board.new()

    board.place_piece(
        Vector2i(4, 0),
        Piece.new(
            Piece.Type.PHARAOH,
            Piece.Team.SILVER
        )
    )

    board.place_piece(
        Vector2i(5, 7),
        Piece.new(
            Piece.Type.PHARAOH,
            Piece.Team.RED
        )
    )

    return board


func create_obelisk(
    team: Piece.Team = Piece.Team.SILVER,
    stack_size: int = 1
) -> Piece:
    return Piece.new(
        Piece.Type.OBELISK,
        team,
        Piece.Facing.NORTH,
        stack_size
    )


func test_classic_board_validation() -> void:
    var board := create_classic_test_board()
    var edition := GameVariant.Edition.KHET_CLASSIC

    check(
        GameRules.is_valid_board(board, edition),
        "Classic board requires no sphinx"
    )

    check(
        not GameRules.is_valid_board(board),
        "Khet 2 requires sphinxes"
    )

    board.place_piece(
        Vector2i(4, 4),
        create_obelisk()
    )

    check(
        GameRules.is_valid_board(board, edition),
        "Classic accepts obelisks"
    )

    board.get_piece(Vector2i(4, 4)).stack_size = 3

    check(
        not GameRules.is_valid_board(board, edition),
        "Classic rejects triple stacks"
    )

    board.remove_piece(Vector2i(4, 4))

    board.place_piece(
        Vector2i(9, 0),
        Piece.new(
            Piece.Type.SPHINX,
            Piece.Team.SILVER,
            Piece.Facing.SOUTH
        )
    )

    check(
        not GameRules.is_valid_board(board, edition),
        "Classic rejects sphinxes"
    )


func test_stacking_rules() -> void:
    var board := create_classic_test_board()
    var edition := GameVariant.Edition.KHET_CLASSIC
    var team := Piece.Team.SILVER

    var origin := Vector2i(4, 3)
    var destination := Vector2i(5, 3)

    board.place_piece(origin, create_obelisk())
    board.place_piece(destination, create_obelisk())

    check(
        GameRules.can_stack(
            board, origin, destination, team, edition
        ),
        "Friendly obelisks can stack"
    )

    check(
        not GameRules.can_stack(
            board, origin, destination, team
        ),
        "Stacking forbidden in Khet 2"
    )

    check(
        not GameRules.can_move(
            board, origin, destination, team, edition
        ),
        "Stacking is not a normal translation"
    )

    check(
        GameRules.apply_action(
            board,
            Move.stack(origin, destination),
            team,
            edition
        ),
        "Stack action succeeds"
    )

    check(
        board.is_empty(origin),
        "Stack origin is empty"
    )

    check(
        board.get_piece(destination).stack_size == 2,
        "Stack contains two obelisks"
    )

    board.place_piece(origin, create_obelisk())

    check(
        not GameRules.can_stack(
            board, origin, destination, team, edition
        ),
        "Triple stack forbidden"
    )

    board.remove_piece(destination)

    board.place_piece(
        destination,
        create_obelisk(Piece.Team.RED)
    )

    check(
        not GameRules.can_stack(
            board, origin, destination, team, edition
        ),
        "Cannot stack with enemy obelisk"
    )

    check(
        not GameRules.can_stack(
            board, origin, origin, team, edition
        ),
        "Cannot stack on same square"
    )


func test_unstacking_rules() -> void:
    var board := create_classic_test_board()
    var edition := GameVariant.Edition.KHET_CLASSIC
    var team := Piece.Team.SILVER

    var origin := Vector2i(4, 3)
    var destination := Vector2i(5, 3)

    board.place_piece(
        origin,
        create_obelisk(team, 2)
    )

    check(
        GameRules.can_move(
            board, origin, destination, team, edition
        ),
        "Whole stack can move"
    )

    check(
        GameRules.can_unstack(
            board, origin, destination, team, edition
        ),
        "Upper obelisk can move"
    )

    var translated := board.copy()

    check(
        GameRules.apply_action(
            translated,
            Move.translate(origin, destination),
            team,
            edition
        ),
        "Whole stack translation succeeds"
    )

    check(
        translated.is_empty(origin)
        and translated.get_piece(destination).stack_size == 2,
        "Whole stack preserved after translation"
    )

    check(
        GameRules.apply_action(
            board,
            Move.unstack(origin, destination),
            team,
            edition
        ),
        "Unstack action succeeds"
    )

    check(
        board.get_piece(origin).stack_size == 1,
        "Bottom obelisk remains"
    )

    check(
        board.get_piece(destination).stack_size == 1,
        "Upper obelisk moved"
    )

    check(
        board.get_piece(origin) != board.get_piece(destination),
        "Separated obelisks are independent instances"
    )

    check(
        not GameRules.can_unstack(
            board,
            origin,
            Vector2i(4, 4),
            team,
            edition
        ),
        "Single obelisk cannot unstack"
    )


func test_classic_swaps() -> void:
    var board := create_classic_test_board()
    var edition := GameVariant.Edition.KHET_CLASSIC
    var team := Piece.Team.SILVER

    var origin := Vector2i(4, 3)
    var destination := Vector2i(5, 3)

    board.place_piece(
        origin,
        Piece.new(
            Piece.Type.SCARAB,
            team
        )
    )

    board.place_piece(
        destination,
        create_obelisk(Piece.Team.RED)
    )

    check(
        GameRules.can_move(
            board, origin, destination, team, edition
        ),
        "Djed can swap with enemy single obelisk"
    )

    board.get_piece(destination).stack_size = 2

    check(
        not GameRules.can_move(
            board, origin, destination, team, edition
        ),
        "Djed cannot swap with double obelisk"
    )

    board.get_piece(destination).stack_size = 1

    check(
        GameRules.apply_action(
            board,
            Move.translate(origin, destination),
            team,
            edition
        ),
        "Djed swap succeeds"
    )

    check(
        board.get_piece(origin).type == Piece.Type.OBELISK
        and board.get_piece(destination).type == Piece.Type.SCARAB,
        "Djed and obelisk exchanged"
    )


func test_classic_game_state() -> void:
    var board := create_classic_test_board()
    var edition := GameVariant.Edition.KHET_CLASSIC

    var origin := Vector2i(4, 3)
    var destination := Vector2i(5, 3)

    board.place_piece(origin, create_obelisk())
    board.place_piece(destination, create_obelisk())

    var state := GameState.new(board, edition)

    var initial_key := state.get_position_key()
    var clone := state.copy()

    check(
        clone.play_move(
            Move.stack(origin, destination),
            true
        ),
        "Classic game state accepts stack move"
    )

    check(
        clone.current_team == Piece.Team.RED,
        "Classic switches player"
    )

    check(
        clone.turn_number == 1,
        "Classic increments turn number"
    )

    check(
        clone.history.size() == 1,
        "Stack move recorded in history"
    )

    check(
        clone.history[0].kind == Move.Kind.STACK,
        "History preserves stack move type"
    )

    check(
        clone.last_laser != null,
        "Classic fires laser after stacking"
    )

    check(
        clone.board_before_laser != null,
        "Classic captures visual state"
    )

    check(
        clone.get_position_key() != initial_key,
        "Stacking changes position key"
    )

    check(
        state.get_position_key() == initial_key,
        "Simulation preserves original state"
    )

    check(
        state.history.is_empty(),
        "Simulation preserves original history"
    )

    var invalid := state.copy()
    var invalid_key := invalid.get_position_key()

    check(
        not invalid.play_move(
            Move.unstack(origin, Vector2i(4, 4))
        ),
        "Illegal move rejected"
    )

    check(
        invalid.get_position_key() == invalid_key
        and invalid.turn_number == 0
        and invalid.history.is_empty(),
        "Illegal move does not mutate state"
    )


func test_classic_legal_moves() -> void:
    var board := create_classic_test_board()
    var edition := GameVariant.Edition.KHET_CLASSIC

    var origin := Vector2i(4, 3)
    var destination := Vector2i(5, 3)

    board.place_piece(
        origin,
        create_obelisk(Piece.Team.SILVER, 2)
    )

    var state := GameState.new(board, edition)
    var moves := state.get_legal_moves_for_piece(origin)

    var has_translation: bool = false
    var has_unstack: bool = false

    for move in moves:
        if move.destination != destination:
            continue

        if move.kind == Move.Kind.TRANSLATION:
            has_translation = true

        if move.kind == Move.Kind.UNSTACK:
            has_unstack = true

    check(
        has_translation,
        "Legal moves include whole stack translation"
    )

    check(
        has_unstack,
        "Legal moves include unstack"
    )

    var all_moves := state.get_legal_moves()

    check(
        not all_moves.is_empty(),
        "Classic generates legal moves"
    )

    var all_valid: bool = true

    for move in all_moves:
        if not GameRules.is_legal_move(
            board,
            move,
            state.current_team,
            edition
        ):
            all_valid = false
            break

    check(
        all_valid,
        "Every generated move is legal"
    )