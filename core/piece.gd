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

var type: Type
var team: Team
var orientation: Facing
var stack_size: int = 1

func _init(
	p_type: Type,
	p_team: Team,
	p_orientation: Facing = Facing.NORTH
) -> void:
	type = p_type
	team = p_team
	orientation = p_orientation


func rotate_clockwise() -> void:
	orientation = ((orientation + 1) % 4) as Facing


func rotate_counterclockwise() -> void:
	orientation = ((orientation + 3) % 4) as Facing


func can_move() -> bool:
	return type != Type.SPHINX


func copy() -> Piece:
	var result := Piece.new(type, team, orientation)
	result.stack_size = stack_size
	return result