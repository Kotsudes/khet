class_name PiecePlacement
extends Resource

@export var position: Vector2i = Vector2i.ZERO
@export var type: Piece.Type = Piece.Type.PYRAMID
@export var team: Piece.Team = Piece.Team.RED
@export var orientation: Piece.Facing = Piece.Facing.NORTH
@export_range(1, 2) var stack_size: int = 1


func _init(
    p_position: Vector2i = Vector2i.ZERO,
    p_type: Piece.Type = Piece.Type.PYRAMID,
    p_team: Piece.Team = Piece.Team.RED,
    p_orientation: Piece.Facing = Piece.Facing.NORTH,
    p_stack_size: int = 1
) -> void:
    position = p_position
    type = p_type
    team = p_team
    orientation = p_orientation
    stack_size = p_stack_size


func create_piece() -> Piece:
    return Piece.new(
        type,
        team,
        orientation,
        stack_size
    )