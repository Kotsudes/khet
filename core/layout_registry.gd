class_name LayoutRegistry
extends RefCounted

enum Layout {
    CLASSIC,
    DYNASTY,
    IMHOTEP
}

const BASE_PATH: String = "res://resources/layouts/"

const LAYOUT_NAMES: Dictionary = {
    Layout.CLASSIC: "Classic",
    Layout.DYNASTY: "Dynasty",
    Layout.IMHOTEP: "Imhotep"
}

const LAYOUT_FILES: Dictionary = {
    Layout.CLASSIC: "classic.tres",
    Layout.DYNASTY: "dynasty.tres",
    Layout.IMHOTEP: "imhotep.tres"
}


static func get_layout(
    layout: Layout,
    edition: GameVariant.Edition = GameVariant.Edition.KHET_2
) -> BoardLayout:
    var path := get_layout_path(layout, edition)

    if not ResourceLoader.exists(path):
        push_error("Layout not found: " + path)
        return null

    var resource := ResourceLoader.load(path) as BoardLayout

    if resource == null:
        push_error("Invalid layout resource: " + path)
        return null

    if resource.edition != edition:
        push_error(
            "Edition mismatch: expected %s, got %s"
            % [edition, resource.edition]
        )
        return null

    if not resource.is_valid():
        push_error("Invalid layout configuration: " + path)
        return null

    return resource.duplicate(true) as BoardLayout


static func get_layout_path(
    layout: Layout,
    edition: GameVariant.Edition
) -> String:
    var directory: String

    match edition:
        GameVariant.Edition.KHET_CLASSIC:
            directory = "khet_1/"
        GameVariant.Edition.KHET_2:
            directory = "khet_2/"
        _:
            return ""

    return BASE_PATH + directory + str(LAYOUT_FILES[layout])


static func get_layout_name(layout: Layout) -> String:
    return str(LAYOUT_NAMES[layout])


static func get_available_layouts(
    edition: GameVariant.Edition
) -> Array[Layout]:
    var result: Array[Layout] = []

    for layout: Layout in [
        Layout.CLASSIC,
        Layout.DYNASTY,
        Layout.IMHOTEP
    ]:
        var path := get_layout_path(layout, edition)

        if ResourceLoader.exists(path):
            result.append(layout)

    return result