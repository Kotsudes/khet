extends SceneTree

const OUTPUT_PATH: String = "res://resources/layouts/"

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
const OBELISK := Piece.Type.OBELISK


func _initialize() -> void:
    var success: bool = true

    # Khet 2.0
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

    # Khet 1.0
    success = save_layout(
        create_classic_v1(),
        "classic.tres"
    ) and success

    success = save_layout(
        create_dynasty_v1(),
        "dynasty.tres"
    ) and success

    success = save_layout(
        create_imhotep_v1(),
        "imhotep.tres"
    ) and success

    quit.call_deferred(0 if success else 1)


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
            orientation,
            placement.stack_size
        )


func create_symmetric_layout(
    layout_name: String,
    pieces: Array,
    edition: GameVariant.Edition = GameVariant.Edition.KHET_2
) -> BoardLayout:
    var layout := BoardLayout.new()

    layout.layout_name = layout_name
    layout.edition = edition

    for entry in pieces:
        var stack_size: int = 1

        if entry.size() == 4:
            stack_size = int(entry[3])

        layout.add_piece(
            entry[0],
            entry[1],
            SILVER,
            entry[2],
            stack_size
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

    var directory := get_output_directory(layout.edition)

    if directory.is_empty():
        printerr("[FAIL] Unsupported edition")
        return false

    var directory_error := DirAccess.make_dir_recursive_absolute(
        ProjectSettings.globalize_path(directory)
    )

    if directory_error != OK:
        printerr("[FAIL] Unable to create directory")
        return false

    var path := directory + filename
    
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
            or source.stack_size != target.stack_size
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


func get_output_directory(
    edition: GameVariant.Edition
) -> String:
    match edition:
        GameVariant.Edition.KHET_CLASSIC:
            return OUTPUT_PATH + "khet_1/"

        GameVariant.Edition.KHET_2:
            return OUTPUT_PATH + "khet_2/"

    return ""


func create_classic_v1() -> BoardLayout:
    return create_symmetric_layout("Classic", [
        # Pharaoh
        [Vector2i(4, 0), PHARAOH, SOUTH],

        # Stacked obelisks
        [Vector2i(3, 0), OBELISK, NORTH, 2],
        [Vector2i(5, 0), OBELISK, NORTH, 2],

        # Djeds
        [Vector2i(4, 3), SCARAB, NORTH],
        [Vector2i(5, 3), SCARAB, EAST],

        # Pyramids
        [Vector2i(2, 0), PYRAMID, SOUTH],
        [Vector2i(7, 1), PYRAMID, EAST],
        [Vector2i(2, 3), PYRAMID, SOUTH],
        [Vector2i(9, 3), PYRAMID, EAST],
        [Vector2i(2, 4), PYRAMID, SOUTH],
        [Vector2i(9, 4), PYRAMID, SOUTH],
        [Vector2i(3, 5), PYRAMID, SOUTH]
    ], GameVariant.Edition.KHET_CLASSIC)


func create_dynasty_v1() -> BoardLayout:
    return create_symmetric_layout("Dynasty", [
        # Pharaoh
        [Vector2i(4, 1), PHARAOH, SOUTH],

        # Stacked obelisks
        [Vector2i(4, 0), OBELISK, NORTH, 2],
        [Vector2i(4, 2), OBELISK, NORTH, 2],

        # Djeds
        [Vector2i(3, 2), SCARAB, NORTH],
        [Vector2i(7, 3), SCARAB, EAST],

        # Pyramids
        [Vector2i(3, 0), PYRAMID, SOUTH],
        [Vector2i(5, 0), PYRAMID, EAST],
        [Vector2i(5, 2), PYRAMID, EAST],
        [Vector2i(9, 2), PYRAMID, EAST],
        [Vector2i(9, 3), PYRAMID, SOUTH],
        [Vector2i(4, 4), PYRAMID, SOUTH],
        [Vector2i(6, 4), PYRAMID, NORTH]
    ], GameVariant.Edition.KHET_CLASSIC)


func create_imhotep_v1() -> BoardLayout:
    return create_symmetric_layout("Imhotep", [
        # Pharaoh
        [Vector2i(4, 0), PHARAOH, SOUTH],

        # Stacked obelisks
        [Vector2i(3, 0), OBELISK, NORTH, 2],
        [Vector2i(5, 0), OBELISK, NORTH, 2],

        # Djeds
        [Vector2i(2, 0), SCARAB, NORTH],
        [Vector2i(4, 3), SCARAB, NORTH],

        # Pyramids
        [Vector2i(3, 2), PYRAMID, SOUTH],
        [Vector2i(1, 3), PYRAMID, SOUTH],
        [Vector2i(9, 3), PYRAMID, EAST],
        [Vector2i(1, 4), PYRAMID, EAST],
        [Vector2i(4, 4), PYRAMID, NORTH],
        [Vector2i(9, 4), PYRAMID, SOUTH],
        [Vector2i(3, 5), PYRAMID, SOUTH]
    ], GameVariant.Edition.KHET_CLASSIC)