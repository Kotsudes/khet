class_name BoardLayout
extends Resource

@export var layout_name: String = "Custom"
@export var placements: Array[PiecePlacement] = []
@export var edition: GameVariant.Edition = GameVariant.Edition.KHET_2


func create_board() -> Board:
    if not is_valid():
        push_error("Invalid board layout")
        return null

    var board := Board.new()

    for placement in placements:
        board.place_piece(
            placement.position,
            placement.create_piece()
        )

    return board


func add_piece(
    position: Vector2i,
    type: Piece.Type,
    team: Piece.Team,
    orientation: Piece.Facing,
    stack_size: int = 1
) -> void:
    placements.append(
        PiecePlacement.new(
            position,
            type,
            team,
            orientation,
            stack_size
        )
    )


func is_valid() -> bool:
    if not GameVariant.is_supported(edition):
        printerr("[Layout] Unsupported edition: ", edition)
        return false

    var board := Board.new()

    for placement in placements:
        if placement == null:
            printerr("[Layout] Null placement")
            return false

        var position := placement.position
        var piece := placement.create_piece()

        if not board.is_inside(position):
            printerr("[Layout] Out of bounds: ", position)
            return false

        if not board.is_empty(position):
            printerr("[Layout] Duplicate position: ", position)
            return false

        if not GameRules.is_supported_piece(piece, edition):
            printerr(
                "[Layout] Unsupported piece at ",
                position
            )
            return false

        if not GameRules.can_occupy(position, piece.team):
            printerr("[Layout] Forbidden square: ", position)
            return false

        if not board.place_piece(position, piece):
            printerr("[Layout] Unable to place piece: ", position)
            return false

    if not GameRules.is_valid_board(board, edition):
        printerr("[Layout] Board validation failed")
        return false

    return true
    

static func demo() -> BoardLayout:
    var layout := BoardLayout.new()
    layout.layout_name = "Demo"

    layout.add_piece(
        Vector2i(0, 7),
        Piece.Type.SPHINX,
        Piece.Team.RED,
        Piece.Facing.NORTH
    )

    layout.add_piece(
        Vector2i(4, 7),
        Piece.Type.PHARAOH,
        Piece.Team.RED,
        Piece.Facing.NORTH
    )

    layout.add_piece(
        Vector2i(3, 5),
        Piece.Type.PYRAMID,
        Piece.Team.RED,
        Piece.Facing.NORTH
    )

    layout.add_piece(
        Vector2i(9, 0),
        Piece.Type.SPHINX,
        Piece.Team.SILVER,
        Piece.Facing.SOUTH
    )

    layout.add_piece(
        Vector2i(5, 0),
        Piece.Type.PHARAOH,
        Piece.Team.SILVER,
        Piece.Facing.SOUTH
    )

    layout.add_piece(
        Vector2i(6, 2),
        Piece.Type.PYRAMID,
        Piece.Team.SILVER,
        Piece.Facing.SOUTH
    )

    return layout


func get_piece_count(
    team: Piece.Team,
    type: Piece.Type
) -> int:
    var count: int = 0

    for placement in placements:
        if placement == null:
            continue

        if placement.team == team and placement.type == type:
            count += placement.stack_size

    return count

func is_complete() -> bool:
    if not is_valid():
        return false

    var expected_counts := GameVariant.get_inventory(edition)

    if expected_counts.is_empty():
        return false

    for team: Piece.Team in [
        Piece.Team.RED,
        Piece.Team.SILVER
    ]:
        for type: Piece.Type in [
            Piece.Type.PHARAOH,
            Piece.Type.PYRAMID,
            Piece.Type.SCARAB,
            Piece.Type.ANUBIS,
            Piece.Type.SPHINX,
            Piece.Type.OBELISK
        ]:
            var expected: int = expected_counts.get(type, 0)
            var actual := get_piece_count(team, type)

            if actual != expected:
                return false

    return true