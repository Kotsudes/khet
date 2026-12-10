extends Node2D

@onready var board_view: BoardView = $BoardView
@onready var controller: GameController = $GameController
@onready var laser_view: LaserView = $LaserView


func _ready() -> void:
    board_view.cell_clicked.connect(
        controller.select_cell
    )

    controller.selection_changed.connect(
    board_view.set_selection
)

    controller.legal_destinations_changed.connect(
        board_view.set_legal_destinations
    )

    controller.board_changed.connect(
        _on_board_changed
    )

    controller.laser_fired.connect(
        _on_laser_fired
    )
    

    _on_board_changed()


func _on_board_changed() -> void:
    if controller.state != null:
        board_view.set_board(
            controller.state.board,
            controller.state.edition
        )


func _on_laser_fired(
    result: LaserEngine.LaserResult
) -> void:
    var snapshot := controller.state.board_before_laser

    if snapshot != null:
        board_view.set_board(
            snapshot,
            controller.state.edition
        )

    await laser_view.play(
        result.path,
        board_view
    )

    controller.finish_animation()

func _input(event: InputEvent) -> void:
    if controller.is_animating:
        return

    if event.is_action_pressed("rotate_clockwise"):
        controller.request_rotation(true)

    elif event.is_action_pressed("rotate_counterclockwise"):
        controller.request_rotation(false)

    elif event.is_action_pressed("restart_game"):
        controller.restart_game()

    elif event is InputEventKey:
        if not event.pressed or event.echo:
            return

        match event.keycode:
            KEY_F5:
                controller.start_layout(
                    LayoutRegistry.Layout.CLASSIC,
                    GameVariant.Edition.KHET_CLASSIC
                )

            KEY_F6:
                controller.start_layout(
                    LayoutRegistry.Layout.DYNASTY,
                    GameVariant.Edition.KHET_CLASSIC
                )

            KEY_F7:
                controller.start_layout(
                    LayoutRegistry.Layout.IMHOTEP,
                    GameVariant.Edition.KHET_CLASSIC
                )

            KEY_F8:
                controller.start_layout(
                    LayoutRegistry.Layout.CLASSIC,
                    GameVariant.Edition.KHET_2
                )

            KEY_F9:
                controller.start_layout(
                    LayoutRegistry.Layout.DYNASTY,
                    GameVariant.Edition.KHET_2
                )

            KEY_F10:
                controller.start_layout(
                    LayoutRegistry.Layout.IMHOTEP,
                    GameVariant.Edition.KHET_2
                )