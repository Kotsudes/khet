extends SceneTree

var passed: int = 0
var failures: int = 0

const EDITION := GameVariant.Edition.KHET_CLASSIC


func _initialize() -> void:
    var layouts: Array[LayoutRegistry.Layout] = [
        LayoutRegistry.Layout.CLASSIC,
        LayoutRegistry.Layout.DYNASTY,
        LayoutRegistry.Layout.IMHOTEP
    ]

    for layout_id in layouts:
        print("")
        print("=== Khet 1.0 / ",
            LayoutRegistry.get_layout_name(layout_id),
            " ==="
        )

        test_layout(layout_id)

    print("")
    print("Phase 3 layouts passed: ", passed)
    print("Phase 3 layouts failures: ", failures)

    quit.call_deferred(1 if failures > 0 else 0)


func check(condition: bool, message: String) -> void:
    if condition:
        passed += 1
        print("[PASS] ", message)
    else:
        failures += 1
        print("[FAIL] ", message)


func test_layout(layout_id: LayoutRegistry.Layout) -> void:
    var layout := LayoutRegistry.get_layout(
        layout_id,
        EDITION
    )

    check(layout != null, "Resource exists")

    if layout == null:
        return

    check(layout.edition == EDITION, "Correct edition")
    check(layout.is_valid(), "Layout is valid")
    check(layout.is_complete(), "Layout is complete")

    test_inventory(layout)
    test_stacks(layout)

    var board := layout.create_board()

    check(board != null, "Board creation")

    if board == null:
        return

    check(
        GameRules.is_valid_board(board, EDITION),
        "Board respects Classic rules"
    )

    test_lasers(board)
    test_game_state(board)
    test_independence(layout)


func test_inventory(layout: BoardLayout) -> void:
    var inventory := GameVariant.get_inventory(EDITION)
    var total: int = 0

    for team: Piece.Team in [
        Piece.Team.RED,
        Piece.Team.SILVER
    ]:
        for type: Piece.Type in [
            Piece.Type.PHARAOH,
            Piece.Type.PYRAMID,
            Piece.Type.SCARAB,
            Piece.Type.OBELISK,
            Piece.Type.ANUBIS,
            Piece.Type.SPHINX
        ]:
            var expected: int = inventory.get(type, 0)
            var actual := layout.get_piece_count(team, type)

            total += actual

            check(
                actual == expected,
                "%s inventory: %s" % [
                    Piece.Team.keys()[team],
                    GameVariant.get_piece_name(EDITION, type)
                ]
            )

    check(total == 28, "28 physical pieces")


func test_stacks(layout: BoardLayout) -> void:
    var valid: bool = true

    var red_stacks: int = 0
    var silver_stacks: int = 0

    for placement in layout.placements:
        if placement.type == Piece.Type.OBELISK:
            if placement.stack_size != 2:
                valid = false

            if placement.team == Piece.Team.RED:
                red_stacks += 1
            else:
                silver_stacks += 1

        elif placement.stack_size != 1:
            valid = false

    check(valid, "All initial stack sizes are valid")

    check(
        red_stacks == 2,
        "Red starts with two double obelisks"
    )

    check(
        silver_stacks == 2,
        "Silver starts with two double obelisks"
    )

    check(
        layout.placements.size() == 24,
        "Layout occupies 24 squares"
    )


func test_lasers(board: Board) -> void:
    for team: Piece.Team in [
        Piece.Team.RED,
        Piece.Team.SILVER
    ]:
        var result := LaserEngine.fire(
            board,
            team,
            EDITION
        )

        check(
            not result.path.is_empty(),
            "Fixed laser produces a path"
        )

        check(
            result.reason != LaserEngine.StopReason.NO_SPHINX,
            "Fixed laser does not require sphinx"
        )

        check(
            result.reason != LaserEngine.StopReason.INVALID_BOARD,
            "Fixed laser accepts board"
        )


func test_game_state(board: Board) -> void:
    var state := GameState.new(board, EDITION)

    check(
        state.current_team == Piece.Team.SILVER,
        "Silver plays first"
    )

    check(
        not state.is_finished(),
        "Initial game is not finished"
    )

    var moves := state.get_legal_moves()

    check(
        not moves.is_empty(),
        "Initial legal moves exist"
    )

    var valid: bool = true

    for move in moves:
        if not GameRules.is_legal_move(
            board,
            move,
            state.current_team,
            EDITION
        ):
            valid = false
            break

    check(valid, "All generated moves are legal")

    var initial_key := state.get_position_key()
    var simulation_valid: bool = true

    for move in moves:
        var simulation := state.copy()

        if not simulation.play_move(move):
            simulation_valid = false
            break

    check(
        simulation_valid,
        "All initial legal moves can be executed"
    )

    check(
        state.get_position_key() == initial_key,
        "Simulations preserve initial state"
    )

    check(
        state.history.is_empty(),
        "Simulations preserve initial history"
    )


func test_independence(layout: BoardLayout) -> void:
    var first := layout.create_board()
    var second := layout.create_board()

    if first == null or second == null:
        check(false, "Independent board creation")
        return

    for placement in layout.placements:
        var position := placement.position

        first.remove_piece(position)

        check(
            second.get_piece(position) != null,
            "Generated boards are independent"
        )

        return

    check(false, "Layout has no pieces")