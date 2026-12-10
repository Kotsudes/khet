extends SceneTree

var failures: int = 0
var passed: int = 0


func check(condition: bool, message: String) -> void:
    if condition:
        passed += 1
        print("[PASS] ", message)
    else:
        failures += 1
        print("[FAIL] ", message)


func _initialize() -> void:
    var layouts: Array[LayoutRegistry.Layout] = [
        LayoutRegistry.Layout.CLASSIC,
        LayoutRegistry.Layout.DYNASTY,
        LayoutRegistry.Layout.IMHOTEP
    ]

    for layout_id in layouts:
        print("")
        print("=== ", LayoutRegistry.get_layout_name(layout_id), " ===")
        test_layout(layout_id)

    finish()

    finish()


func test_inventory(
    layout: BoardLayout,
    team: Piece.Team
) -> void:
    var name := "Red" if team == Piece.Team.RED else "Silver"

    var expected_counts: Dictionary = {
        Piece.Type.PHARAOH: 1,
        Piece.Type.SPHINX: 1,
        Piece.Type.PYRAMID: 7,
        Piece.Type.ANUBIS: 2,
        Piece.Type.SCARAB: 2
    }

    for type: Piece.Type in expected_counts:
        check(
            layout.get_piece_count(team, type) == expected_counts[type],
            name + " inventory: " + Piece.Type.keys()[type]
        )


func test_symmetry(board: Board) -> void:
    var valid: bool = true

    for y in range(Board.HEIGHT):
        for x in range(Board.WIDTH):
            var position := Vector2i(x, y)
            var piece := board.get_piece(position)

            if piece == null:
                continue

            var opposite_position := Vector2i(
                Board.WIDTH - 1 - x,
                Board.HEIGHT - 1 - y
            )

            var opposite := board.get_piece(opposite_position)

            if opposite == null:
                valid = false
                continue

            if (
                opposite.team == piece.team
                or opposite.type != piece.type
                or opposite.orientation != (piece.orientation + 2) % 4
            ):
                valid = false

    check(valid, "Layout has central symmetry")


func test_independence(layout: BoardLayout) -> void:
    var first := layout.create_board()
    var second := layout.create_board()

    if first == null or second == null:
        check(false, "Independent board creation")
        return

    first.remove_piece(Vector2i(9, 0))

    check(
        second.get_piece(Vector2i(9, 0)) != null,
        "Boards are independent"
    )

    var third := layout.create_board()

    check(
        third != null
        and third.get_piece(Vector2i(9, 0)) != null,
        "Layout remains unchanged"
    )


func finish() -> void:
    print("")
    print("Phase 2 passed: ", passed)
    print("Phase 2 failures: ", failures)

    quit(1 if failures > 0 else 0)


func test_layout(layout_id: LayoutRegistry.Layout) -> void:
    var layout := LayoutRegistry.get_layout(layout_id)

    check(layout != null, "Resource exists")

    if layout == null:
        return

    check(layout.is_valid(), "Layout is valid")
    check(layout.is_complete(), "Layout is complete")

    check(
        layout.placements.size() == 26,
        "Layout contains 26 pieces"
    )

    check(
        layout.edition == GameVariant.Edition.KHET_2,
        "Layout uses Khet 2 rules"
    )

    for team: Piece.Team in [
        Piece.Team.RED,
        Piece.Team.SILVER
    ]:
        test_inventory(layout, team)

    var board := layout.create_board()

    check(board != null, "Board creation")

    if board == null:
        return

    check(
        GameRules.is_valid_board(board),
        "Board respects game rules"
    )

    test_symmetry(board)
    test_independence(layout)

    var state := GameState.new(board, layout.edition)

    check(
        state.current_team == Piece.Team.SILVER,
        "Silver plays first"
    )

    check(
        not state.get_legal_moves().is_empty(),
        "Starting player has legal moves"
    )

    check(
        not state.is_finished(),
        "Game is not finished at initialization"
    )