class_name Piece
extends RefCounted

enum Type {
    PHARAOH,
    PYRAMID,
    SCARAB,
    ANUBIS,
    SPHINX,
    OBELISK
}

enum Team {
    RED,
    SILVER
}

enum Facing {
    NORTH,
    EAST,
    SOUTH,
    WEST
}

const MAX_STACK_SIZE: int = 2

var type: Type
var team: Team
var orientation: Facing
var stack_size: int = 1


func _init(
    p_type: Type,
    p_team: Team,
    p_orientation: Facing = Facing.NORTH,
    p_stack_size: int = 1
) -> void:
    type = p_type
    team = p_team
    orientation = p_orientation
    stack_size = p_stack_size


func rotate_clockwise() -> void:
    orientation = ((orientation + 1) % 4) as Facing


func rotate_counterclockwise() -> void:
    orientation = ((orientation + 3) % 4) as Facing


func can_move() -> bool:
    return type != Type.SPHINX


func is_obelisk() -> bool:
    return type == Type.OBELISK


func is_stacked() -> bool:
    return is_obelisk() and stack_size == MAX_STACK_SIZE


func can_stack_with(other: Piece) -> bool:
    return (
        other != null
        and other != self
        and is_obelisk()
        and other.is_obelisk()
        and team == other.team
        and stack_size == 1
        and other.stack_size == 1
    )

func can_unstack() -> bool:
    return is_stacked()


func absorb_laser_hit() -> bool:
    if is_stacked():
        stack_size -= 1
        return true

    return false


func copy() -> Piece:
    return Piece.new(
        type,
        team,
        orientation,
        stack_size
    )