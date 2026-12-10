extends SceneTree

const OUTPUT_PATH: String = "res://resources/layouts/khet_2/"

const RED := Piece.Team.RED
const SILVER := Piece.Team.SILVER

const NORTH := Piece.Facing.NORTH
const EAST := Piece.Facing.EAST
const SOUTH := Piece.Facing.SOUTH
const WEST := Piece.Facing.WEST

const PHARAOH := Piece.Type.PHARAOH
const PYRAMID := Piece.Type.PYRAMID
const SCARAB := Piece.Type.SCARAB
const ANUBIS := Piece.Type.ANUBIS
const SPHINX := Piece.Type.SPHINX


func _initialize() -> void:
    var directory_error := DirAccess.make_dir_recursive_absolute(
        ProjectSettings.globalize_path(OUTPUT_PATH)
    )

    if directory_error != OK:
        printerr("Unable to create layout directory")
        quit(1)
        return

    var success := true

    success = save_layout(
        create_classic(),
        "classic.tres"
    ) and success

    success = save_layout(
        create_dynasty(),
        "dynasty.tres"
    ) and success

    success = save_layout(
        create_imhotep(),
        "imhotep.tres"
    ) and success

    quit(0 if success else 1)


func create_imhotep() -> BoardLayout:
    return create_symmetric_layout("Imhotep", [
        # Pharaoh
        [Vector2i(4, 0), PHARAOH, SOUTH],

        # Sphinx
        [Vector2i(9, 0), SPHINX, SOUTH],

        # Anubis
        [Vector2i(3, 0), ANUBIS, SOUTH],
        [Vector2i(5, 0), ANUBIS, SOUTH],

        # Scarabs
        [Vector2i(2, 0), SCARAB, WEST],
        [Vector2i(4, 3), SCARAB, WEST],

        # Pyramids
        [Vector2i(1, 3), PYRAMID, WEST],
        [Vector2i(1, 4), PYRAMID, SOUTH],
        [Vector2i(3, 2), PYRAMID, SOUTH],
        [Vector2i(3, 5), PYRAMID, WEST],
        [Vector2i(4, 4), PYRAMID, EAST],
        [Vector2i(9, 3), PYRAMID, SOUTH],
        [Vector2i(9, 4), PYRAMID, WEST]
    ])


func create_classic() -> BoardLayout:
    return create_symmetric_layout("Classic", [
        # Pharaoh
        [Vector2i(4, 0), PHARAOH, SOUTH],

        # Sphinx
        [Vector2i(9, 0), SPHINX, SOUTH],

        # Anubis
        [Vector2i(3, 0), ANUBIS, SOUTH],
        [Vector2i(5, 0), ANUBIS, SOUTH],

        # Scarabs
        [Vector2i(4, 3), SCARAB, WEST],
        [Vector2i(5, 3), SCARAB, NORTH],

        # Pyramids
        [Vector2i(2, 0), PYRAMID, WEST],
        [Vector2i(7, 1), PYRAMID, SOUTH],
        [Vector2i(2, 3), PYRAMID, WEST],
        [Vector2i(9, 3), PYRAMID, NORTH],
        [Vector2i(2, 4), PYRAMID, NORTH],
        [Vector2i(9, 4), PYRAMID, WEST],
        [Vector2i(3, 5), PYRAMID, WEST]
    ])


func create_dynasty() -> BoardLayout:
    return create_symmetric_layout("Dynasty", [
        # Pharaoh
        [Vector2i(4, 1), PHARAOH, SOUTH],

        # Sphinx
        [Vector2i(9, 0), SPHINX, SOUTH],

        # Anubis
        [Vector2i(4, 0), ANUBIS, SOUTH],
        [Vector2i(4, 2), ANUBIS, SOUTH],

        # Scarabs
        [Vector2i(3, 2), SCARAB, EAST],
        [Vector2i(7, 3), SCARAB, NORTH],

        # Pyramids
        [Vector2i(3, 0), PYRAMID, WEST],
        [Vector2i(4, 4), PYRAMID, WEST],
        [Vector2i(5, 0), PYRAMID, NORTH],
        [Vector2i(5, 2), PYRAMID, NORTH],
        [Vector2i(6, 4), PYRAMID, EAST],
        [Vector2i(9, 2), PYRAMID, SOUTH],
        [Vector2i(9, 3), PYRAMID, WEST]
    ])


func add_opposite_team(layout: BoardLayout) -> void:
    var original_placements := layout.placements.duplicate()

    for placement: PiecePlacement in original_placements:
        if placement.team != SILVER:
            continue

        var position := Vector2i(
            Board.WIDTH - 1 - placement.position.x,
            Board.HEIGHT - 1 - placement.position.y
        )

        var orientation := (
            (placement.orientation + 2) % 4
        ) as Piece.Facing

        layout.add_piece(
            position,
            placement.type,
            RED,
            orientation
        )


func create_symmetric_layout(
    layout_name: String,
    pieces: Array
) -> BoardLayout:
    var layout := BoardLayout.new()

    layout.layout_name = layout_name
    layout.edition = GameVariant.Edition.KHET_2

    for entry in pieces:
        layout.add_piece(
            entry[0],
            entry[1],
            SILVER,
            entry[2]
        )

    add_opposite_team(layout)

    return layout


func save_layout(
    layout: BoardLayout,
    filename: String
) -> bool:
    if not layout.is_complete():
        printerr("[FAIL] Invalid source layout")
        return false

    print("[PASS] Source layout is valid")

    var path := OUTPUT_PATH + filename
    var error := ResourceSaver.save(layout, path)

    if error != OK:
        printerr("[FAIL] Unable to save: ", error)
        return false

    print("[PASS] Resource saved")

    var loaded := ResourceLoader.load(
        path,
        "",
        ResourceLoader.CACHE_MODE_IGNORE
    ) as BoardLayout

    if loaded == null:
        printerr("[FAIL] Unable to reload resource")
        return false

    print("[PASS] Resource loaded")

    if loaded.placements.size() != layout.placements.size():
        printerr("[FAIL] Placement count mismatch")
        return false

    for i in range(layout.placements.size()):
        var source := layout.placements[i]
        var target := loaded.placements[i]

        if target == null:
            printerr("[FAIL] Null placement: ", i)
            return false

        if (
            source.position != target.position
            or source.type != target.type
            or source.team != target.team
            or source.orientation != target.orientation
        ):
            printerr("[FAIL] Serialization mismatch at index ", i)

            printerr(
                "Expected: ",
                source.position, " ",
                source.type, " ",
                source.team, " ",
                source.orientation
            )

            printerr(
                "Actual: ",
                target.position, " ",
                target.type, " ",
                target.team, " ",
                target.orientation
            )

            return false

    print("[PASS] Serialization matches source")

    if not loaded.is_complete():
        printerr("[FAIL] Reloaded layout is invalid")
        return false

    print("[PASS] Reloaded layout is valid")
    print("[PASS] Generated: ", path)

    return true