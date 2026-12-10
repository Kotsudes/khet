class_name LaserEngine
extends RefCounted

enum StopReason {
    OUT_OF_BOARD,
    DESTROYED,
    BLOCKED,
    LOOP,
    NO_SPHINX,
    INVALID_BOARD
}


class LaserResult extends RefCounted:
    var path: Array[Vector2i] = []
    var destroyed_position: Vector2i = Vector2i(-1, -1)
    var reason: StopReason = StopReason.OUT_OF_BOARD


const CARDINALS: Array[Vector2i] = [
    Vector2i.UP,
    Vector2i.RIGHT,
    Vector2i.DOWN,
    Vector2i.LEFT
]


static func fire(
    board: Board,
    team: Piece.Team,
    edition: GameVariant.Edition = GameVariant.Edition.KHET_2
) -> LaserResult:
    var result := LaserResult.new()

    if (
        board == null
        or not GameVariant.is_supported(edition)
        or team not in [Piece.Team.RED, Piece.Team.SILVER]
    ):
        result.reason = StopReason.INVALID_BOARD
        return result

    var origin: Vector2i
    var direction: Vector2i

    # Resolve the laser source according to the edition.
    match edition:
        GameVariant.Edition.KHET_CLASSIC:
            origin = GameVariant.get_fixed_laser_origin(team)
            direction = GameVariant.get_fixed_laser_direction(team)

        GameVariant.Edition.KHET_2:
            origin = find_sphinx(board, team)

            if not board.is_inside(origin):
                result.reason = StopReason.NO_SPHINX
                return result

            var sphinx := board.get_piece(origin)

            if not GameRules.is_valid_sphinx_position(origin, team):
                result.reason = StopReason.INVALID_BOARD
                return result

            direction = GameRules.get_direction(
                sphinx.orientation
            )

        _:
            result.reason = StopReason.INVALID_BOARD
            return result

    if (
        direction == Vector2i.ZERO
        or not board.is_inside(origin + direction)
    ):
        result.reason = StopReason.INVALID_BOARD
        return result

    var position := origin
    var visited: Dictionary = {}

    result.path.append(origin)

    while true:
        position += direction
        result.path.append(position)

        # The laser exits the playing area.
        if not board.is_inside(position):
            result.reason = StopReason.OUT_OF_BOARD
            return result

        # Detect repeated laser states.
        var key := Vector4i(
            position.x,
            position.y,
            direction.x,
            direction.y
        )

        if visited.has(key):
            result.reason = StopReason.LOOP
            return result

        visited[key] = true

        var piece := board.get_piece(position)

        if piece == null:
            continue

        if not GameVariant.supports_piece(edition, piece.type):
            result.reason = StopReason.INVALID_BOARD
            return result

        if piece.team not in [Piece.Team.RED, Piece.Team.SILVER]:
            result.reason = StopReason.INVALID_BOARD
            return result

        if int(piece.orientation) not in [0, 1, 2, 3]:
            result.reason = StopReason.INVALID_BOARD
            return result

        if piece.type == Piece.Type.OBELISK:
            if piece.stack_size not in [1, 2]:
                result.reason = StopReason.INVALID_BOARD
                return result
        elif piece.stack_size != 1:
            result.reason = StopReason.INVALID_BOARD
            return result

        match piece.type:
            Piece.Type.PHARAOH:
                result.destroyed_position = position
                result.reason = StopReason.DESTROYED
                return result

            Piece.Type.SPHINX:
                result.reason = StopReason.BLOCKED
                return result

            Piece.Type.ANUBIS:
                var front := GameRules.get_direction(
                    piece.orientation
                )

                if -direction == front:
                    result.reason = StopReason.BLOCKED
                else:
                    result.destroyed_position = position
                    result.reason = StopReason.DESTROYED

                return result

            Piece.Type.PYRAMID:
                var reflected := reflect(
                    direction,
                    piece.orientation,
                    false
                )

                if reflected == Vector2i.ZERO:
                    result.destroyed_position = position
                    result.reason = StopReason.DESTROYED
                    return result

                direction = reflected

            Piece.Type.SCARAB:
                direction = reflect(
                    direction,
                    piece.orientation,
                    true
                )

            Piece.Type.OBELISK:
                result.destroyed_position = position
                result.reason = StopReason.DESTROYED
                return result

    return result

static func reflect(
    direction: Vector2i,
    orientation: Piece.Facing,
    double_sided: bool
) -> Vector2i:
    var incoming_side := CARDINALS.find(-direction)

    if incoming_side == -1:
        return Vector2i.ZERO

    var local_side := posmod(
        incoming_side - int(orientation),
        4
    )

    var outgoing_side: int

    match local_side:
        0:
            outgoing_side = 1

        1:
            outgoing_side = 0

        2:
            if not double_sided:
                return Vector2i.ZERO

            outgoing_side = 3

        3:
            if not double_sided:
                return Vector2i.ZERO

            outgoing_side = 2

        _:
            return Vector2i.ZERO

    return CARDINALS[
        posmod(outgoing_side + int(orientation), 4)
    ]


static func find_sphinx(
    board: Board,
    team: Piece.Team
) -> Vector2i:
    for y in range(Board.HEIGHT):
        for x in range(Board.WIDTH):
            var position := Vector2i(x, y)
            var piece := board.get_piece(position)

            if piece == null:
                continue

            if (
                piece.type == Piece.Type.SPHINX
                and piece.team == team
            ):
                return position

    return Vector2i(-1, -1)
