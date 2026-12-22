extends SceneTree
## Province performance probe.
##
## Prints the numbers the province plan asks for on the current machine:
## index load, per-country load+bake time, province draw cost per frame and
## static memory before/after loading. Run with:
##   godot --headless --path . --script res://tools/measure_provinces.gd
## Desktop headless numbers are not Android numbers; they only show the cost
## trend and catch regressions.

const ProvinceData = preload("res://scripts/province_data.gd")
const ProvinceLayer = preload("res://scripts/province_layer.gd")
const COUNTRIES := ["TUR", "NLD", "CHE"]
const MEASURED_FRAMES := 60
const ZOOM_LEVELS := [1.0, 2.0, 4.0, 8.0]
const VIEWPORT := Vector2(1280.0, 720.0)
## Longitude/latitude the sweep keeps centred (Turkey).
const FOCUS := Vector2(35.0, 39.0)


func _initialize() -> void:
    _measure.call_deferred()


func _measure() -> void:
    var memory_before := float(Performance.get_monitor(Performance.MEMORY_STATIC)) / 1048576.0

    var index_started := Time.get_ticks_usec()
    var data := ProvinceData.new()
    var loaded := data.load_index()
    var index_ms := float(Time.get_ticks_usec() - index_started) / 1000.0
    if not loaded:
        push_error("Province index did not load")
        quit(1)
        return

    var layer := ProvinceLayer.new(data)
    var per_country: Dictionary = {}
    for iso3 in COUNTRIES:
        var started := Time.get_ticks_usec()
        var ok := layer.ensure_country(iso3)
        var elapsed := float(Time.get_ticks_usec() - started) / 1000.0
        if not ok:
            push_error("Country did not bake: " + iso3)
            quit(1)
            return
        per_country[iso3] = elapsed

    var memory_after := float(Performance.get_monitor(Performance.MEMORY_STATIC)) / 1048576.0

    print("province index load: %.2f ms" % index_ms)
    for iso3 in COUNTRIES:
        print("load+bake %s: %.2f ms (%d provinces, %d triangles)" % [
            iso3, float(per_country[iso3]), data.province_count(iso3), layer.triangle_count(iso3)
        ])
    print("static memory: %.1f MB -> %.1f MB (+%.1f MB for %d provinces)" % [
        memory_before, memory_after, memory_after - memory_before, data.province_records.size()
    ])

    # Zoom sweep: the same measurement at every zoom the game allows, so a
    # deeper zoom cannot hide a per-frame cost increase.
    var canvas := ProbeCanvas.new()
    canvas.layer = layer
    root.add_child(canvas)
    for zoom in ZOOM_LEVELS:
        canvas.zoom = zoom
        canvas.draw_ms = 0.0
        canvas.frames = 0
        canvas.drawn = 0.0
        canvas.queue_redraw()
        await process_frame
        for frame in range(MEASURED_FRAMES):
            canvas.queue_redraw()
            await process_frame
        var average := canvas.draw_ms / float(maxi(canvas.frames, 1))
        var span := VIEWPORT.x / canvas.last_scale if canvas.last_scale > 0.0 else 0.0
        print("zoom %.1f: %.3f ms/frame draw, %.0f provinces drawn, %.0f deg across the screen" % [
            zoom, average, canvas.drawn, span
        ])
    canvas.queue_free()
    quit()


class ProbeCanvas:
    extends Node2D

    var layer
    var zoom := 1.0
    var drawn := 0.0
    var draw_ms := 0.0
    var frames := 0
    var last_scale := 0.0

    func _draw() -> void:
        # Same scale and centring formula as scripts/main.gd.
        var map_scale := minf(VIEWPORT.x / 360.0, VIEWPORT.y / 180.0) * 0.92 * zoom
        var map_center := VIEWPORT * 0.5 + Vector2(-FOCUS.x * map_scale, FOCUS.y * map_scale)
        last_scale = map_scale
        var started := Time.get_ticks_usec()
        drawn = float(layer.draw_visible(
            self, map_scale, map_center, Rect2(Vector2.ZERO, VIEWPORT), "", Callable(_fill), 1.2
        ))
        draw_ms += float(Time.get_ticks_usec() - started) / 1000.0
        frames += 1

    func _fill(_province_id: String) -> Color:
        return Color(0.5, 0.4, 0.3, 1.0)
