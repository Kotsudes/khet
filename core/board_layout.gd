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
    orientation: Piece.Facing
) -> void:
    placements.append(
        PiecePlacement.new(
            position,
            type,
            team,
            orientation
        )
    )


func is_valid() -> bool:
    if edition != GameVariant.Edition.KHET_2:
        return false

    var board := Board.new()
    for placement in placements:
        if placement == null:
            return false
        if not board.place_piece(placement.position, placement.create_piece()):
            return false

    return GameRules.is_valid_board(board)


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
            count += 1

    return count


func is_complete() -> bool:
    if not is_valid():
        return false

    if edition != GameVariant.Edition.KHET_2:
        return false

    if placements.size() != 26:
        return false

    var expected_counts: Dictionary = {
        Piece.Type.PHARAOH: 1,
        Piece.Type.SPHINX: 1,
        Piece.Type.SCARAB: 2,
        Piece.Type.ANUBIS: 2,
        Piece.Type.PYRAMID: 7,
        Piece.Type.OBELISK: 0
    }

    for team: Piece.Team in [
        Piece.Team.RED,
        Piece.Team.SILVER
    ]:
        for type: Piece.Type in expected_counts:
            if get_piece_count(team, type) != expected_counts[type]:
                return false

    return true