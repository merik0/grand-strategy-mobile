extends SceneTree

const Clock = preload("res://scripts/simulation_clock.gd")
const GameState = preload("res://scripts/game_state.gd")
const TestCheck = preload("res://tests/test_check.gd")


func _initialize() -> void:
    _run_test.call_deferred()


func _check(condition: bool, message: String) -> bool:
    return TestCheck.check(self, condition, message)


## Feeds `seconds` of real time in small frames and returns the days simulated.
func _run_seconds(clock, seconds: float, step: float = 0.05) -> int:
    var total_days := 0
    var remaining := seconds
    while remaining > 0.0:
        total_days += clock.advance(minf(step, remaining))
        remaining -= step
    return total_days


func _run_test() -> void:
    var clock = Clock.new()

    # --- defaults -----------------------------------------------------------
    if not _check(clock.iso_date() == "1936-01-01", "default start date is 1936-01-01 (%s)" % clock.iso_date()):
        return
    if not _check(clock.speed == Clock.DEFAULT_SPEED, "default speed is applied"):
        return
    if not _check(not clock.paused, "the clock starts running"):
        return
    if not _check(clock.elapsed_days == 0, "no days have elapsed at start"):
        return
    if not _check(clock.date_dict().keys().size() == 3
            and clock.date_dict().has("year")
            and clock.date_dict().has("month")
            and clock.date_dict().has("day"),
            "date_dict uses the same keys as game_state.game_date"):
        return

    # --- calendar helpers ---------------------------------------------------
    if not _check(Clock.is_leap_year(1936), "1936 is a leap year"):
        return
    if not _check(not Clock.is_leap_year(1937), "1937 is not a leap year"):
        return
    if not _check(not Clock.is_leap_year(1900), "1900 is not a leap year"):
        return
    if not _check(Clock.is_leap_year(2000), "2000 is a leap year"):
        return
    if not _check(Clock.days_in_month(1936, 2) == 29, "February 1936 has 29 days"):
        return
    if not _check(Clock.days_in_month(1937, 2) == 28, "February 1937 has 28 days"):
        return
    if not _check(Clock.days_in_month(1936, 12) == 31, "December has 31 days"):
        return
    if not _check(Clock.days_in_month(1936, 0) == 0 and Clock.days_in_month(1936, 13) == 0,
            "impossible months report zero days"):
        return

    # --- month transitions --------------------------------------------------
    if not _check(clock.set_date(1936, 1, 31), "set_date accepts 1936-01-31"):
        return
    if not _check(_run_seconds(clock, 1.0) == 1, "one second at the default speed simulates one day"):
        return
    if not _check(clock.iso_date() == "1936-02-01", "31 January rolls into 1 February (%s)" % clock.iso_date()):
        return

    # Leap day: 1936 is a leap year, so February has 29 days.
    clock.set_date(1936, 2, 28)
    _run_seconds(clock, 1.0)
    if not _check(clock.iso_date() == "1936-02-29", "28 February 1936 rolls into the leap day (%s)" % clock.iso_date()):
        return
    _run_seconds(clock, 1.0)
    if not _check(clock.iso_date() == "1936-03-01", "29 February 1936 rolls into 1 March (%s)" % clock.iso_date()):
        return

    # 1937 is not a leap year.
    clock.set_date(1937, 2, 28)
    _run_seconds(clock, 1.0)
    if not _check(clock.iso_date() == "1937-03-01", "28 February 1937 rolls into 1 March (%s)" % clock.iso_date()):
        return

    # --- year transitions ---------------------------------------------------
    var year_events: Array = []
    var month_events: Array = []
    var day_events: Array = []
    clock.year_advanced.connect(func(new_year: int) -> void: year_events.append(new_year))
    clock.month_advanced.connect(func(new_year: int, new_month: int) -> void: month_events.append(Vector2i(new_year, new_month)))
    clock.day_advanced.connect(func(date: Dictionary) -> void: day_events.append(date))

    clock.set_date(1936, 12, 31)
    day_events.clear()
    _run_seconds(clock, 1.0)
    if not _check(clock.iso_date() == "1937-01-01", "31 December rolls into 1 January (%s)" % clock.iso_date()):
        return
    if not _check(year_events == [1937], "the year signal fires once with 1937"):
        return
    if not _check(month_events.size() == 1 and month_events[0] == Vector2i(1937, 1),
            "the month signal fires once for January 1937"):
        return
    if not _check(day_events.size() == 1 and int(day_events[0]["day"]) == 1, "the day signal carries the new date"):
        return

    # A full year of 1936 (leap) is 366 days.
    clock.set_date(1936, 1, 1)
    var days_in_1936 := Clock.absolute_day_of(1937, 1, 1) - Clock.absolute_day_of(1936, 1, 1)
    if not _check(days_in_1936 == 366, "1936 has 366 days (%d)" % days_in_1936):
        return
    var days_in_1937 := Clock.absolute_day_of(1938, 1, 1) - Clock.absolute_day_of(1937, 1, 1)
    if not _check(days_in_1937 == 365, "1937 has 365 days (%d)" % days_in_1937):
        return
    if not _check(Clock.absolute_day_of(1936, 12, 31) + 1 == Clock.absolute_day_of(1937, 1, 1),
            "day numbers stay continuous across the new year"):
        return

    # --- pause --------------------------------------------------------------
    clock.set_date(1936, 5, 10)
    clock.pause()
    if not _check(clock.paused, "pause sets the paused flag"):
        return
    if not _check(_run_seconds(clock, 5.0) == 0, "a paused clock simulates no days"):
        return
    if not _check(clock.iso_date() == "1936-05-10", "a paused clock keeps its date (%s)" % clock.iso_date()):
        return
    clock.resume()
    if not _check(not clock.paused, "resume clears the paused flag"):
        return
    if not _check(_run_seconds(clock, 1.0) == 1, "a resumed clock simulates days again"):
        return
    clock.toggle_pause()
    if not _check(clock.paused, "toggle_pause pauses a running clock"):
        return
    clock.toggle_pause()
    if not _check(not clock.paused, "toggle_pause resumes a paused clock"):
        return

    # --- speeds -------------------------------------------------------------
    if not _check(not clock.set_speed(0), "speed 0 is rejected"):
        return
    if not _check(not clock.set_speed(6), "speed 6 is rejected"):
        return
    if not _check(clock.speed == Clock.DEFAULT_SPEED, "a rejected speed leaves the speed unchanged"):
        return

    clock.set_speed(1)
    clock.set_date(1936, 6, 1)
    if not _check(_run_seconds(clock, 3.0) == 3, "3 seconds at 1x is 3 days"):
        return
    clock.set_speed(5)
    clock.set_date(1936, 6, 1)
    if not _check(_run_seconds(clock, 3.0) == 20, "3 seconds at 5x is 20 days"):
        return
    clock.set_speed(3)
    clock.set_date(1936, 6, 1)
    if not _check(_run_seconds(clock, 3.0) == 6, "3 seconds at 3x is 6 days"):
        return
    if not _check(is_equal_approx(clock.seconds_per_day(), 0.5), "speed 3 is half a second per day"):
        return

    # A speed change mid-frame keeps the accumulated fraction and the date valid.
    clock.set_speed(1)
    clock.set_date(1936, 7, 1)
    clock.advance(0.5)
    clock.set_speed(5)
    if not _check(clock.advance(0.15) == 1, "raising the speed finishes the pending day"):
        return
    if not _check(clock.iso_date() == "1936-07-02", "the date stays valid after a speed change (%s)" % clock.iso_date()):
        return

    # --- no catch-up burst --------------------------------------------------
    clock.set_speed(1)
    clock.set_date(1936, 8, 1)
    if not _check(_run_seconds(clock, 0.9) == 0, "less than one day of real time simulates nothing"):
        return
    clock.pause()
    clock.resume()
    if not _check(_run_seconds(clock, 0.9) == 0, "resuming does not replay the time spent paused"):
        return
    if not _check(clock.iso_date() == "1936-08-01", "the date is untouched by the pause cycle"):
        return
    clock.set_date(1936, 8, 1)
    if not _check(clock.advance(10.0) == 0, "a ten second stall at 1x does not fast-forward the game"):
        return
    clock.set_date(1936, 8, 1)
    clock.set_speed(5)
    if not _check(clock.advance(10.0) == 1, "a ten second stall at 5x advances at most one day"):
        return

    # --- frame chunking and determinism ------------------------------------
    var chunked = Clock.new()
    chunked.set_speed(2)
    var single = Clock.new()
    single.set_speed(2)
    for _index in range(200):
        chunked.advance(0.01)
    for _index in range(100):
        single.advance(0.02)
    if not _check(chunked.iso_date() == single.iso_date(),
            "the same real time in different frame sizes gives the same date (%s vs %s)" % [
                chunked.iso_date(), single.iso_date()
            ]):
        return
    if not _check(chunked.elapsed_days == single.elapsed_days, "frame size does not change the elapsed days"):
        return

    var first_run = Clock.new()
    var second_run = Clock.new()
    for run_clock in [first_run, second_run]:
        run_clock.set_speed(4)
        for _index in range(500):
            run_clock.advance(0.03)
    if not _check(first_run.iso_date() == second_run.iso_date()
            and first_run.elapsed_days == second_run.elapsed_days,
            "two identical runs reach the same date"):
        return
    if not _check(first_run.elapsed_days > 0, "the determinism run actually simulated days"):
        return

    # --- long run -----------------------------------------------------------
    var long_run = Clock.new()
    long_run.set_speed(5)
    for _index in range(366):
        _run_seconds(long_run, 0.15, 0.05)
    if not _check(long_run.iso_date() == "1937-01-01",
            "366 simulated days from 1936-01-01 reach 1937-01-01 (%s)" % long_run.iso_date()):
        return
    if not _check(long_run.elapsed_days == 366, "366 simulated days are counted (%d)" % long_run.elapsed_days):
        return

    # --- save round trip ----------------------------------------------------
    var saved_clock = Clock.new()
    saved_clock.set_start_date(1939, 9, 1)
    saved_clock.set_speed(4)
    saved_clock.pause()
    saved_clock.set_date(1940, 2, 28)
    saved_clock.elapsed_days = 180
    var payload: Dictionary = saved_clock.to_dict()
    var json_round_trip = JSON.parse_string(JSON.stringify(payload))
    if not _check(json_round_trip is Dictionary, "the clock payload survives JSON"):
        return
    var restored = Clock.new()
    if not _check(restored.apply_dict(json_round_trip), "a valid payload is accepted"):
        return
    if not _check(restored.iso_date() == "1940-02-28", "the restored date matches (%s)" % restored.iso_date()):
        return
    if not _check(restored.speed == 4 and restored.paused, "the restored speed and pause state match"):
        return
    if not _check(restored.start_year == 1939 and restored.start_month == 9 and restored.start_day == 1,
            "the restored scenario start matches"):
        return
    if not _check(restored.elapsed_days == 180, "the restored elapsed days match (%d)" % restored.elapsed_days):
        return

    # Damaged payloads are rejected and leave the clock untouched.
    var guarded = Clock.new()
    guarded.set_date(1941, 6, 15)
    var rejected := [
        {"year": 1941, "month": 13, "day": 1},
        {"year": 1941, "month": 6, "day": 32},
        {"year": 0, "month": 6, "day": 1},
        {"year": 1941, "month": 6, "day": 15, "speed": 9},
        {"year": 1930, "month": 1, "day": 1},
        {"year": "abc", "month": 6, "day": 1},
    ]
    for payload_variant in rejected:
        if not _check(not guarded.apply_dict(payload_variant), "a damaged payload is rejected: %s" % [payload_variant]):
            return
    if not _check(guarded.iso_date() == "1941-06-15", "rejected payloads leave the date untouched (%s)" % guarded.iso_date()):
        return

    # --- compatibility with the existing save payload -----------------------
    var game_state = GameState.new()
    var compatible = Clock.new()
    compatible.set_date(1937, 3, 1)
    game_state.game_date = compatible.date_dict()
    var state_payload: Dictionary = game_state.to_dict()
    var stored_date: Dictionary = state_payload["game_date"]
    if not _check(int(stored_date["year"]) == 1937 and int(stored_date["month"]) == 3 and int(stored_date["day"]) == 1,
            "game_state stores the clock date without a format change"):
        return
    var reloaded_state = GameState.new()
    reloaded_state.apply_dict(state_payload, {}, {})
    if not _check(int(reloaded_state.game_date["year"]) == 1937, "game_state reloads the stored date"):
        return
    var rebuilt_clock = Clock.new()
    if not _check(rebuilt_clock.apply_dict(reloaded_state.game_date),
            "a clock can be rebuilt from the existing game_date payload"):
        return
    if not _check(rebuilt_clock.iso_date() == "1937-03-01", "the rebuilt clock matches the save (%s)" % rebuilt_clock.iso_date()):
        return

    # --- scenario start -----------------------------------------------------
    var scenario = Clock.new()
    if not _check(scenario.set_start_date(1939, 8, 24), "a scenario start date is accepted"):
        return
    if not _check(scenario.iso_date() == "1939-08-24", "the clock sits on the scenario start"):
        return
    if not _check(not scenario.set_start_date(1939, 2, 30), "an impossible start date is rejected"):
        return
    if not _check(not scenario.set_date(1939, 2, 29), "29 February is rejected in a non-leap year"):
        return
    scenario.reset()
    if not _check(scenario.iso_date() == "1936-01-01" and scenario.elapsed_days == 0 and not scenario.paused,
            "reset returns the clock to the default start"):
        return

    print("OK: simulation clock keeps a Gregorian date, honours pause and 1x-5x speeds, rejects damaged saves and matches the existing game_date payload")
    quit()
