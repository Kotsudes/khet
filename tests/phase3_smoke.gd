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