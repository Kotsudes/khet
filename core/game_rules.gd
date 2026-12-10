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


# --------------------------------------------------
# Board validation
# --------------------------------------------------

static func is_supported_piece(
    piece: Piece,
    edition: GameVariant.Edition = GameVariant.Edition.KHET_2
) -> bool:
    if piece == null:
        return false

    if not GameVariant.supports_piece(edition, piece.type):
        return false

    if piece.team not in [Piece.Team.RED, Piece.Team.SILVER]:
        return false

    if int(piece.orientation) not in [0, 1, 2, 3]:
        return false

    if piece.type == Piece.Type.OBELISK:
        return piece.stack_size in [1, 2]

    return piece.stack_size == 1


static func is_valid_board(
    board: Board,
    edition: GameVariant.Edition = GameVariant.Edition.KHET_2
) -> bool:
    if board == null or not GameVariant.is_supported(edition):
        return false

    var pharaohs: Array[int] = [0, 0]
    var sphinxes: Array[int] = [0, 0]

    for y in range(Board.HEIGHT):
        for x in range(Board.WIDTH):
            var position := Vector2i(x, y)
            var piece := board.get_piece(position)

            if piece == null:
                continue

            if not is_supported_piece(piece, edition):
                return false

            if not can_occupy(position, piece.team):
                return false

            match piece.type:
                Piece.Type.PHARAOH:
                    pharaohs[piece.team] += 1

                Piece.Type.SPHINX:
                    if not is_valid_sphinx_position(
                        position,
                        piece.team
                    ):
                        return false

                    if not board.is_inside(
                        position + get_direction(piece.orientation)
                    ):
                        return false

                    sphinxes[piece.team] += 1

    if pharaohs != [1, 1]:
        return false

    if GameVariant.uses_sphinx(edition):
        return sphinxes == [1, 1]

    return sphinxes == [0, 0]


static func is_valid_sphinx_position(
    position: Vector2i,
    team: Piece.Team
) -> bool:
    match team:
        Piece.Team.RED:
            return position == Vector2i(0, Board.HEIGHT - 1)

        Piece.Team.SILVER:
            return position == Vector2i(Board.WIDTH - 1, 0)

    return false


static func can_occupy(
    position: Vector2i,
    team: Piece.Team
) -> bool:
    if (
        position.x < 0
        or position.x >= Board.WIDTH
        or position.y < 0
        or position.y >= Board.HEIGHT
    ):
        return false

    if team not in [Piece.Team.RED, Piece.Team.SILVER]:
        return false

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


# --------------------------------------------------
# Translation and swap
# --------------------------------------------------

static func can_move(
    board: Board,
    from: Vector2i,
    to: Vector2i,
    team: Piece.Team,
    edition: GameVariant.Edition = GameVariant.Edition.KHET_2
) -> bool:
    if board == null:
        return false

    if not board.is_inside(from) or not board.is_inside(to):
        return false

    if not is_adjacent(from, to):
        return false

    var piece := board.get_piece(from)

    if not is_supported_piece(piece, edition):
        return false

    if piece.team != team or not piece.can_move():
        return false

    if not can_occupy(to, piece.team):
        return false

    var target := board.get_piece(to)

    if target == null:
        return true

    return can_swap(piece, target, from, to, edition)


static func can_swap(
    piece: Piece,
    target: Piece,
    from: Vector2i,
    to: Vector2i,
    edition: GameVariant.Edition = GameVariant.Edition.KHET_2
) -> bool:
    if not is_supported_piece(piece, edition):
        return false

    if not is_supported_piece(target, edition):
        return false

    if piece.type != Piece.Type.SCARAB:
        return false

    if not is_adjacent(from, to):
        return false

    match target.type:
        Piece.Type.PYRAMID:
            pass

        Piece.Type.ANUBIS:
            if edition != GameVariant.Edition.KHET_2:
                return false

        Piece.Type.OBELISK:
            if edition != GameVariant.Edition.KHET_CLASSIC:
                return false

            if target.stack_size != 1:
                return false

        _:
            return false

    return (
        can_occupy(to, piece.team)
        and can_occupy(from, target.team)
    )


static func apply_move(
    board: Board,
    from: Vector2i,
    to: Vector2i,
    team: Piece.Team,
    edition: GameVariant.Edition = GameVariant.Edition.KHET_2
) -> bool:
    if not can_move(board, from, to, team, edition):
        return false

    if board.is_empty(to):
        return board.move_piece(from, to)

    return board.swap_pieces(from, to)


# --------------------------------------------------
# Rotation
# --------------------------------------------------

static func can_rotate(
    board: Board,
    position: Vector2i,
    team: Piece.Team,
    clockwise: bool,
    edition: GameVariant.Edition = GameVariant.Edition.KHET_2
) -> bool:
    if board == null:
        return false

    var piece := board.get_piece(position)

    if not is_supported_piece(piece, edition):
        return false

    if piece.team != team:
        return false

    if piece.type != Piece.Type.SPHINX:
        return true

    if not is_valid_sphinx_position(position, team):
        return false

    var offset := 1 if clockwise else 3

    var next_orientation := (
        (piece.orientation + offset) % 4
    ) as Piece.Facing

    return board.is_inside(
        position + get_direction(next_orientation)
    )


static func apply_rotation(
    board: Board,
    position: Vector2i,
    team: Piece.Team,
    clockwise: bool,
    edition: GameVariant.Edition = GameVariant.Edition.KHET_2
) -> bool:
    if not can_rotate(
        board,
        position,
        team,
        clockwise,
        edition
    ):
        return false

    var piece := board.get_piece(position)

    if clockwise:
        piece.rotate_clockwise()
    else:
        piece.rotate_counterclockwise()

    return true


# --------------------------------------------------
# Obelisk stacking
# --------------------------------------------------

static func can_stack(
    board: Board,
    from: Vector2i,
    to: Vector2i,
    team: Piece.Team,
    edition: GameVariant.Edition = GameVariant.Edition.KHET_2
) -> bool:
    if board == null:
        return false

    if not GameVariant.supports_stacking(edition):
        return false

    if not board.is_inside(from) or not board.is_inside(to):
        return false

    if not is_adjacent(from, to):
        return false

    var piece := board.get_piece(from)
    var target := board.get_piece(to)

    if not is_supported_piece(piece, edition):
        return false

    if not is_supported_piece(target, edition):
        return false

    if piece.team != team:
        return false

    if not can_occupy(to, piece.team):
        return false

    return piece.can_stack_with(target)


static func apply_stack(
    board: Board,
    from: Vector2i,
    to: Vector2i,
    team: Piece.Team,
    edition: GameVariant.Edition = GameVariant.Edition.KHET_2
) -> bool:
    if not can_stack(board, from, to, team, edition):
        return false

    var target := board.get_piece(to)
    var removed := board.remove_piece(from)

    if removed == null:
        return false

    target.stack_size += removed.stack_size

    return true


static func can_unstack(
    board: Board,
    from: Vector2i,
    to: Vector2i,
    team: Piece.Team,
    edition: GameVariant.Edition = GameVariant.Edition.KHET_2
) -> bool:
    if board == null:
        return false

    if not GameVariant.supports_stacking(edition):
        return false

    if not board.is_inside(from) or not board.is_inside(to):
        return false

    if not is_adjacent(from, to):
        return false

    var piece := board.get_piece(from)

    if not is_supported_piece(piece, edition):
        return false

    if piece.team != team:
        return false

    if not piece.can_unstack():
        return false

    if not can_occupy(to, piece.team):
        return false

    return board.is_empty(to)


static func apply_unstack(
    board: Board,
    from: Vector2i,
    to: Vector2i,
    team: Piece.Team,
    edition: GameVariant.Edition = GameVariant.Edition.KHET_2
) -> bool:
    if not can_unstack(board, from, to, team, edition):
        return false

    var source := board.get_piece(from)

    var new_piece := Piece.new(
        Piece.Type.OBELISK,
        source.team,
        source.orientation,
        1
    )

    if not board.place_piece(to, new_piece):
        return false

    source.stack_size -= 1

    return true


# --------------------------------------------------
# Unified move API
# --------------------------------------------------

static func is_legal_move(
    board: Board,
    move: Move,
    team: Piece.Team,
    edition: GameVariant.Edition = GameVariant.Edition.KHET_2
) -> bool:
    if board == null or move == null:
        return false

    match move.kind:
        Move.Kind.TRANSLATION:
            return can_move(
                board,
                move.origin,
                move.destination,
                team,
                edition
            )

        Move.Kind.ROTATION:
            if move.origin != move.destination:
                return false

            return can_rotate(
                board,
                move.origin,
                team,
                move.clockwise,
                edition
            )

        Move.Kind.STACK:
            return can_stack(
                board,
                move.origin,
                move.destination,
                team,
                edition
            )

        Move.Kind.UNSTACK:
            return can_unstack(
                board,
                move.origin,
                move.destination,
                team,
                edition
            )

    return false


static func apply_action(
    board: Board,
    move: Move,
    team: Piece.Team,
    edition: GameVariant.Edition = GameVariant.Edition.KHET_2
) -> bool:
    if not is_legal_move(board, move, team, edition):
        return false

    match move.kind:
        Move.Kind.TRANSLATION:
            return apply_move(
                board,
                move.origin,
                move.destination,
                team,
                edition
            )

        Move.Kind.ROTATION:
            return apply_rotation(
                board,
                move.origin,
                team,
                move.clockwise,
                edition
            )

        Move.Kind.STACK:
            return apply_stack(
                board,
                move.origin,
                move.destination,
                team,
                edition
            )

        Move.Kind.UNSTACK:
            return apply_unstack(
                board,
                move.origin,
                move.destination,
                team,
                edition
            )

    return false


# --------------------------------------------------
# Legal move generation
# --------------------------------------------------

static func get_legal_destinations(
    board: Board,
    position: Vector2i,
    team: Piece.Team,
    edition: GameVariant.Edition = GameVariant.Edition.KHET_2
) -> Array[Vector2i]:
    var destinations: Array[Vector2i] = []

    for direction in DIRECTIONS:
        var destination := position + direction

        if (
            can_move(board, position, destination, team, edition)
            or can_stack(board, position, destination, team, edition)
            or can_unstack(board, position, destination, team, edition)
        ):
            destinations.append(destination)

    return destinations


static func get_legal_moves_for_piece(
    board: Board,
    position: Vector2i,
    team: Piece.Team,
    edition: GameVariant.Edition = GameVariant.Edition.KHET_2
) -> Array[Move]:
    var moves: Array[Move] = []

    if board == null:
        return moves

    var piece := board.get_piece(position)

    if not is_supported_piece(piece, edition):
        return moves

    if piece.team != team:
        return moves

    for direction in DIRECTIONS:
        var destination := position + direction

        if can_move(board, position, destination, team, edition):
            moves.append(
                Move.translate(position, destination)
            )

        if can_stack(board, position, destination, team, edition):
            moves.append(
                Move.stack(position, destination)
            )

        if can_unstack(board, position, destination, team, edition):
            moves.append(
                Move.unstack(position, destination)
            )

    for clockwise: bool in [true, false]:
        if can_rotate(
            board,
            position,
            team,
            clockwise,
            edition
        ):
            moves.append(
                Move.rotate(position, clockwise)
            )

    return moves