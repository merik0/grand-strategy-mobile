extends SceneTree

const MainScript = preload("res://scripts/main.gd")
const TestCheck = preload("res://tests/test_check.gd")

const SAVE_PATH := "user://saves/slot1.json"


func _initialize() -> void:
    _run_test.call_deferred()


func _run_test() -> void:
    var main := MainScript.new()
    root.add_child(main)
    await process_frame
    await process_frame

    if not TestCheck.check(self, main.province_data != null, "province data loads with the scene"):
        main.queue_free()
        return
    if not TestCheck.check(self, main.province_layer != null, "province layer is created"):
        main.queue_free()
        return
    if not TestCheck.check(self, main.game_state != null, "game state is created"):
        main.queue_free()
        return
    if not TestCheck.check(
            self,
            main.game_state.province_owners.size() == 122,
            "all prototype provinces have owners"
    ):
        main.queue_free()
        return
    if not TestCheck.check(
            self,
            main.province_layer.prepared_countries().is_empty(),
            "province geometry stays unloaded at the default zoom"
    ):
        main.queue_free()
        return

    # Below the province zoom threshold a tap must never select a province.
    main.zoom_level = 1.2
    main.province_layer.ensure_country("TUR")
    var turkey_province: Dictionary = main.province_layer.get_provinces("TUR")[0]
    var sample: Vector2 = turkey_province["sample_point"]
    main._select_at(main._world_to_screen(sample.x, sample.y))
    if not TestCheck.check(
            self,
            main.selected_province_id.is_empty(),
            "a tap below the province zoom threshold selects no province"
    ):
        main.queue_free()
        return

    # Above the threshold the same point selects the province.
    main.zoom_level = 2.5
    if not TestCheck.check(self, main._province_zoom_active(), "province zoom is active at 2.5"):
        main.queue_free()
        return
    main.camera_offset = Vector2(-35.0 * main._map_scale(), 39.0 * main._map_scale())
    main.queue_redraw()
    await process_frame
    await process_frame
    if not TestCheck.check(
            self,
            not main.province_layer.prepared_countries().is_empty(),
            "entering province zoom prepares the visible country"
    ):
        main.queue_free()
        return
    main._select_at(main._world_to_screen(sample.x, sample.y))
    if not TestCheck.check(
            self,
            main.selected_province_id == str(turkey_province["id"]),
            "a tap at province zoom selects the province under the finger (%s)" % main.selected_province_id
    ):
        main.queue_free()
        return

    var panel_data: Dictionary = main._province_panel_data(main.selected_province_id)
    if not TestCheck.check(
            self,
            str(panel_data.get("display_name", "")) == str(turkey_province["display_name"]),
            "the panel shows the Turkish province name"
    ):
        main.queue_free()
        return
    if not TestCheck.check(
            self,
            str(panel_data.get("country_name", "")) == "Türkiye",
            "the panel shows the Turkish parent country name"
    ):
        main.queue_free()
        return
    if not TestCheck.check(
            self,
            str(panel_data.get("owner_name", "")) == "Türkiye",
            "the panel shows the Turkish owner name"
    ):
        main.queue_free()
        return

    var panel = main.country_info_panel
    var viewport: Vector2 = main.get_viewport_rect().size
    var layout: Dictionary = main._hud_layout(viewport)
    panel.update_panel("", "", "", viewport, layout, panel_data, "")
    if not TestCheck.check(
            self,
            panel.country_label.text == str(turkey_province["display_name"]),
            "the panel heading label shows the province"
    ):
        main.queue_free()
        return
    if not TestCheck.check(
            self,
            panel.continent_label.text.begins_with("Sahip: Türkiye"),
            "the panel shows the owner line"
    ):
        main.queue_free()
        return
    if not TestCheck.check(
            self,
            panel.heading_label.text == "İL BİLGİSİ",
            "the panel switches to province mode"
    ):
        main.queue_free()
        return

    # Ownership is state: the debug action changes the owner and the panel follows.
    main._cycle_province_owner()
    var new_owner: String = main.game_state.get_province_owner(main.selected_province_id)
    if not TestCheck.check(self, new_owner != "cty:TUR", "the owner changes to another country"):
        main.queue_free()
        return
    var updated: Dictionary = main._province_panel_data(main.selected_province_id)
    if not TestCheck.check(
            self,
            str(updated.get("owner_name", "")) != "Türkiye",
            "the panel reflects the new owner"
    ):
        main.queue_free()
        return
    if not TestCheck.check(
            self,
            str(updated.get("country_name", "")) == "Türkiye",
            "the parent country does not change with the owner"
    ):
        main.queue_free()
        return

    # HUD action buttons: inside the viewport and clear of the zoom buttons.
    for key in ["save_rect", "load_rect", "country_back_rect", "owner_rect"]:
        var rect: Rect2 = layout[key]
        if not TestCheck.check(
                self,
                rect.position.x >= 0.0 and rect.end.x <= viewport.x and rect.position.y >= 0.0 and rect.end.y <= viewport.y,
                "%s stays inside the viewport" % key
        ):
            main.queue_free()
            return
    if not TestCheck.check(
            self,
            not (layout["owner_rect"] as Rect2).intersects(layout["zoom_in_rect"]),
            "action buttons do not overlap the zoom buttons"
    ):
        main.queue_free()
        return
    if not TestCheck.check(
            self,
            (layout["save_rect"] as Rect2).end.y <= float(layout["bottom_y"]),
            "action buttons stay above the information panel"
    ):
        main.queue_free()
        return

    # Save then load through the HUD handlers.
    if not TestCheck.check(
            self,
            main._handle_action_button((layout["save_rect"] as Rect2).get_center()),
            "the save button is handled"
    ):
        main.queue_free()
        return
    if not TestCheck.check(self, FileAccess.file_exists(SAVE_PATH), "the save file is written"):
        main.queue_free()
        return

    main.game_state.reset(main.province_data.province_records)
    if not TestCheck.check(
            self,
            main.game_state.get_province_owner(main.selected_province_id) == "cty:TUR",
            "the state was reset before loading"
    ):
        main.queue_free()
        return
    if not TestCheck.check(
            self,
            main._handle_action_button((layout["load_rect"] as Rect2).get_center()),
            "the load button is handled"
    ):
        main.queue_free()
        return
    if not TestCheck.check(
            self,
            main.game_state.get_province_owner(main.selected_province_id) == new_owner,
            "loading restores the saved owner"
    ):
        main.queue_free()
        return

    # The back button returns to country selection.
    if not TestCheck.check(
            self,
            main._handle_action_button((layout["country_back_rect"] as Rect2).get_center()),
            "the back button is handled"
    ):
        main.queue_free()
        return
    if not TestCheck.check(
            self,
            main.selected_province_id.is_empty(),
            "the back button clears the province selection"
    ):
        main.queue_free()
        return
    if not TestCheck.check(
            self,
            not main._handle_action_button(Vector2(viewport.x * 0.5, viewport.y * 0.5)),
            "a tap on the map is not treated as an action button"
    ):
        main.queue_free()
        return

    DirAccess.remove_absolute(SAVE_PATH)
    main.queue_free()
    print("OK: province selection, panel, ownership and save/load wiring verified")
    quit()
