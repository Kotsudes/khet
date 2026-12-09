class_name GameRules
extends RefCounted

const DIRECTIONS: Array[Vector2i] = [
    Vector2i(-1, -1),
    Vector2i(0, -1),
    Vector2i(1, -1),
    Vector2i(-1, 0),
    Vector2i(1, 0),
    Vector2i(-1, 1),
    Vector2i(0, 1),
    Vector2i(1, 1)
]


static func can_move(
    board: Board,
    from: Vector2i,
    to: Vector2i,
    team: Piece.Team
) -> bool:
    if not board.is_inside(from) or not board.is_inside(to):
        return false

    if not is_adjacent(from, to):
        return false

    var piece := board.get_piece(from)

    if piece == null or piece.team != team:
        return false

    if not piece.can_move():
        return false

    if not can_occupy(to, piece.team):
        return false

    var target := board.get_piece(to)

    if target == null:
        return true

    return can_swap(piece, target, from, to)


static func can_swap(
    piece: Piece,
    target: Piece,
    from: Vector2i,
    to: Vector2i
) -> bool:
    if piece == null or target == null:
        return false

    if piece.type != Piece.Type.SCARAB:
        return false

    if not is_adjacent(from, to):
        return false

    if target.type not in [
        Piece.Type.PYRAMID,
        Piece.Type.ANUBIS
    ]:
        return false

    return (
        can_occupy(to, piece.team)
        and can_occupy(from, target.team)
    )


static func can_rotate(
    board: Board,
    position: Vector2i,
    team: Piece.Team,
    clockwise: bool
) -> bool:
    var piece := board.get_piece(position)

    if piece == null or piece.team != team:
        return false

    if piece.type != Piece.Type.SPHINX:
        return true

    var offset := 1 if clockwise else 3

    var next_orientation := (
        (piece.orientation + offset) % 4
    ) as Piece.Facing

    var direction := get_direction(next_orientation)

    return board.is_inside(position + direction)


static func can_occupy(
    position: Vector2i,
    team: Piece.Team
) -> bool:
    var last_x := Board.WIDTH - 1
    var last_y := Board.HEIGHT - 1

    var is_red_square := (
        position.x == 0
        or (
            position.x == last_x - 1
            and position.y in [0, last_y]
        )
    )

    var is_silver_square := (
        position.x == last_x
        or (
            position.x == 1
            and position.y in [0, last_y]
        )
    )

    if is_red_square:
        return team == Piece.Team.RED

    if is_silver_square:
        return team == Piece.Team.SILVER

    return true


static func is_adjacent(
    from: Vector2i,
    to: Vector2i
) -> bool:
    var difference := (to - from).abs()

    return (
        from != to
        and difference.x <= 1
        and difference.y <= 1
    )


static func get_direction(
    orientation: Piece.Facing
) -> Vector2i:
    match orientation:
        Piece.Facing.NORTH:
            return Vector2i.UP
        Piece.Facing.EAST:
            return Vector2i.RIGHT
        Piece.Facing.SOUTH:
            return Vector2i.DOWN
        Piece.Facing.WEST:
            return Vector2i.LEFT

    return Vector2i.ZERO


static func get_legal_destinations(
    board: Board,
    position: Vector2i,
    team: Piece.Team
) -> Array[Vector2i]:
    var destinations: Array[Vector2i] = []

    for direction in DIRECTIONS:
        var destination := position + direction

        if can_move(board, position, destination, team):
            destinations.append(destination)

    return destinations


static func apply_move(
    board: Board,
    from: Vector2i,
    to: Vector2i,
    team: Piece.Team
) -> bool:
    if not can_move(board, from, to, team):
        return false

    if board.is_empty(to):
        return board.move_piece(from, to)

    return board.swap_pieces(from, to)


static func apply_rotation(
    board: Board,
    position: Vector2i,
    team: Piece.Team,
    clockwise: bool
) -> bool:
    if not can_rotate(board, position, team, clockwise):
        return false

    var piece := board.get_piece(position)

    if clockwise:
        piece.rotate_clockwise()
    else:
        piece.rotate_counterclockwise()

    return true