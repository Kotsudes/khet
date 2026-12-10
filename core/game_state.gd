class_name GameState
extends RefCounted

enum Status {
    PLAYING,
    RED_WINS,
    SILVER_WINS,
    DRAW
}

var board: Board
var current_team: Piece.Team = Piece.Team.SILVER
var status: Status = Status.PLAYING
var edition: GameVariant.Edition

var turn_number: int = 0

var history: Array[Move] = []
var last_laser: LaserEngine.LaserResult
var board_before_laser: Board

var _repetitions: Dictionary = {}


func _init(
    initial_board: Board,
    p_edition: GameVariant.Edition = GameVariant.Edition.KHET_2
) -> void:
    board = initial_board
    edition = p_edition

    _record_position()

func is_finished() -> bool:
    return status != Status.PLAYING


func play_move(
    move: Move,
    capture_visual_state: bool = false
) -> bool:
    if is_finished() or move == null or edition != GameVariant.Edition.KHET_2:
        return false

    if not GameRules.is_valid_board(board):
        return false

    var success := false

    match move.kind:
        Move.Kind.TRANSLATION:
            success = GameRules.apply_move(
                board,
                move.origin,
                move.destination,
                current_team
            )

        Move.Kind.ROTATION:
            success = GameRules.apply_rotation(
                board,
                move.origin,
                current_team,
                move.clockwise
            )

    if not success:
        return false

    history.append(move.copy())

    board_before_laser = null

    if capture_visual_state:
        board_before_laser = board.copy()

    last_laser = LaserEngine.fire(
        board,
        current_team,
        edition
    )

    _resolve_laser()

    turn_number += 1

    if not is_finished():
        current_team = opposite_team(current_team)
        _record_position()

    return true


func _resolve_laser() -> void:
    if last_laser == null:
        return

    if last_laser.reason != LaserEngine.StopReason.DESTROYED:
        return

    var position := last_laser.destroyed_position
    var piece := board.get_piece(position)

    if piece == null:
        return

    # A stacked obelisk loses only its upper piece.
    if piece.absorb_laser_hit():
        return

    var destroyed := board.remove_piece(position)

    if destroyed == null:
        return

    if destroyed.type != Piece.Type.PHARAOH:
        return

    if destroyed.team == Piece.Team.RED:
        status = Status.SILVER_WINS
    else:
        status = Status.RED_WINS

func get_legal_moves() -> Array[Move]:
    var moves: Array[Move] = []

    if is_finished() or edition != GameVariant.Edition.KHET_2 or not GameRules.is_valid_board(board):
        return moves

    for y in range(Board.HEIGHT):
        for x in range(Board.WIDTH):
            var position := Vector2i(x, y)
            var piece := board.get_piece(position)

            if piece == null or piece.team != current_team:
                continue

            var destinations := GameRules.get_legal_destinations(
                board,
                position,
                current_team
            )

            for destination in destinations:
                moves.append(
                    Move.translate(position, destination)
                )

            for clockwise in [true, false]:
                if GameRules.can_rotate(
                    board,
                    position,
                    current_team,
                    clockwise
                ):
                    moves.append(
                        Move.rotate(position, clockwise)
                    )

    return moves


func get_position_key() -> String:
    var values := PackedStringArray()

    values.append(str(edition))
    values.append(str(current_team))

    for y in range(Board.HEIGHT):
        for x in range(Board.WIDTH):
            var piece := board.get_piece(Vector2i(x, y))

            if piece == null:
                values.append("-")
                continue

            values.append(
                "%d:%d:%d:%d" % [
                    piece.type,
                    piece.team,
                    piece.orientation,
                    piece.stack_size
                ]
            )

    return "|".join(values)


func _record_position() -> void:
    var key := get_position_key()

    _repetitions[key] = (
        int(_repetitions.get(key, 0)) + 1
    )


func can_claim_draw() -> bool:
    if is_finished():
        return false

    return int(
        _repetitions.get(get_position_key(), 0)
    ) >= 3


func claim_draw() -> bool:
    if not can_claim_draw():
        return false

    status = Status.DRAW
    return true


static func opposite_team(team: Piece.Team) -> Piece.Team:
    if team == Piece.Team.RED:
        return Piece.Team.SILVER

    return Piece.Team.RED


func copy(include_history: bool = true) -> GameState:
    var state := GameState.new(board.copy(), edition)

    state.current_team = current_team
    state.status = status
    state.turn_number = turn_number

    state._repetitions = _repetitions.duplicate()

    if board_before_laser != null:
        state.board_before_laser = board_before_laser.copy()

    if last_laser != null:
        state.last_laser = LaserEngine.LaserResult.new()
        state.last_laser.path = last_laser.path.duplicate()
        state.last_laser.reason = last_laser.reason
        state.last_laser.destroyed_position = (
            last_laser.destroyed_position
        )

    if include_history:
        for move in history:
            state.history.append(move.copy())

    return state
