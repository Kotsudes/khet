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
    var board := Board.new()
    var occupied: Dictionary = {}
    var pharaohs: Array[int] = [0, 0]
    var sphinxes: Array[int] = [0, 0]

    for placement in placements:
        if placement == null:
            return false

        var position := placement.position
        var team := placement.team

        if not board.is_inside(position):
            return false

        if occupied.has(position):
            return false

        if not GameRules.can_occupy(position, team):
            return false

        occupied[position] = true

        match placement.type:
            Piece.Type.PHARAOH:
                pharaohs[team] += 1

            Piece.Type.SPHINX:
                if not _is_valid_sphinx(board, placement):
                    return false

                sphinxes[team] += 1

    return (
        pharaohs == [1, 1]
        and sphinxes == [1, 1]
    )


func _is_valid_sphinx(
    board: Board,
    placement: PiecePlacement
) -> bool:
    var expected_position := (
        Vector2i(0, Board.HEIGHT - 1)
        if placement.team == Piece.Team.RED
        else Vector2i(Board.WIDTH - 1, 0)
    )

    if placement.position != expected_position:
        return false

    var direction := GameRules.get_direction(
        placement.orientation
    )

    return board.is_inside(
        placement.position + direction
    )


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