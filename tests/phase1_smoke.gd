extends SceneTree

var failures: int = 0


func check(condition: bool, message: String) -> void:
    if not condition:
        failures += 1
        print("[FAIL] ", message)
    else:
        print("[PASS] ", message)


func _initialize() -> void:
    var board := BoardLayout.demo().create_board()

    if board == null:
        printerr("Demo layout invalid")
        quit(1)
        return

    # Board validation
    check(
        GameRules.is_valid_board(board),
        "Demo board must be valid"
    )

    # Sphinx rules
    check(
        not GameRules.can_move(
            board,
            Vector2i(9, 0),
            Vector2i(8, 0),
            Piece.Team.SILVER
        ),
        "Sphinx cannot translate"
    )

    check(
        GameRules.can_rotate(
            board,
            Vector2i(9, 0),
            Piece.Team.SILVER,
            true
        ),
        "Sphinx may face west"
    )

    check(
        not GameRules.can_rotate(
            board,
            Vector2i(9, 0),
            Piece.Team.SILVER,
            false
        ),
        "Sphinx cannot face east"
    )

    # Board boundaries and restricted cells
    check(
        not GameRules.can_occupy(
            Vector2i(-1, 0),
            Piece.Team.RED
        ),
        "Out of bounds"
    )

    check(
        not GameRules.can_occupy(
            Vector2i(0, 3),
            Piece.Team.SILVER
        ),
        "Enemy zone"
    )

    # State initialization and cloning
    var state := GameState.new(board)
    var before := state.get_position_key()
    var clone := state.copy()

    check(
        clone.play_move(
            Move.rotate(Vector2i(9, 0), true),
            true
        ),
        "Valid rotation"
    )

    check(
        state.get_position_key() == before
        and state.history.is_empty(),
        "Simulation must not mutate original"
    )

    check(
        clone.history.size() == 1
        and clone.turn_number == 1,
        "One committed move"
    )

    # Self-inflicted Pharaoh destruction
    check(
        clone.status == GameState.Status.RED_WINS,
        "Own pharaoh destroyed: opponent wins"
    )

    check(
        clone.board.get_piece(Vector2i(5, 0)) == null,
        "Destroyed pharaoh removed"
    )

    # Normal turn without ending the game
    var normal := state.copy()

    check(
        normal.play_move(
            Move.translate(
                Vector2i(5, 0),
                Vector2i(5, 1)
            )
        ),
        "Non-terminal translation"
    )

    check(
        normal.status == GameState.Status.PLAYING
        and normal.current_team == Piece.Team.RED,
        "Turn switches after non-terminal move"
    )

    # Invalid Khet 2.0 board
    var invalid := board.copy()

    invalid.place_piece(
        Vector2i(4, 4),
        Piece.new(Piece.Type.OBELISK, Piece.Team.RED)
    )

    check(
        not GameRules.is_valid_board(invalid),
        "Obelisk forbidden in Khet 2"
    )

    check(
        not GameState.new(invalid).play_move(
            Move.rotate(Vector2i(9, 0), true)
        ),
        "Invalid board cannot play"
    )

    # Laser reflections
    check(
        LaserEngine.reflect(
            Vector2i.DOWN,
            Piece.Facing.NORTH,
            false
        ) == Vector2i.RIGHT,
        "Pyramid reflection"
    )

    check(
        LaserEngine.reflect(
            Vector2i.UP,
            Piece.Facing.NORTH,
            false
        ) == Vector2i.ZERO,
        "Pyramid vulnerable side"
    )

    check(
        LaserEngine.reflect(
            Vector2i.UP,
            Piece.Facing.NORTH,
            true
        ) == Vector2i.LEFT,
        "Scarab reflection"
    )

    # Test summary
    print("Phase 1 failures: ", failures)
    quit(1 if failures > 0 else 0)