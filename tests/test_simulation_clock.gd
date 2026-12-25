extends SceneTree

const Clock = preload("res://scripts/simulation_clock.gd")
const GameState = preload("res://scripts/game_state.gd")
const TestCheck = preload("res://tests/test_check.gd")


func _initialize() -> void:
    _run_test.call_deferred()


func _check(condition: bool, message: String) -> bool:
    return TestCheck.check(self, condition, message)


## Checks [condition, message] pairs and stops at the first failure.
func _expect(pairs: Array) -> bool:
    for pair in pairs:
        if not _check(bool(pair[0]), str(pair[1])):
            return false
    return true


## Feeds `seconds` of real time in small frames and returns the days simulated.
func _run_seconds(clock, seconds: float, step: float = 0.05) -> int:
    var total := 0
    var remaining := seconds
    while remaining > 0.0:
        total += clock.advance(minf(step, remaining))
        remaining -= step
    return total


func _run_test() -> void:
    var sections: Array[Callable] = [
        _test_defaults,
        _test_calendar_helpers,
        _test_month_rollovers,
        _test_year_rollover_and_signals,
        _test_pause_keeps_progress,
        _test_pause_resume_cycles,
        _test_speeds,
        _test_speed_change,
        _test_stall_clamp,
        _test_frame_chunking,
        _test_determinism,
        _test_long_run,
        _test_guard_rails,
        _test_reentrancy,
        _test_pause_inside_signal,
        _test_date_rule_consistency,
        _test_save_round_trip,
        _test_partial_day_survives_save,
        _test_bad_time_values,
        _test_damaged_payloads,
        _test_game_state_compatibility,
        _test_scenario_start,
    ]
    for section in sections:
        if not section.call():
            return
    print("OK: simulation clock keeps a Gregorian date, honours pause and 1x-5x speeds, "
        + "rejects damaged saves and matches the existing game_date payload")
    quit()


func _test_defaults() -> bool:
    var clock = Clock.new()
    return _expect([
        [clock.iso_date() == "1936-01-01", "default start date is 1936-01-01 (%s)" % clock.iso_date()],
        [clock.speed == Clock.DEFAULT_SPEED, "default speed is applied"],
        [not clock.paused, "the clock starts running"],
        [clock.elapsed_days == 0, "no days have elapsed at start"],
        [clock.day_progress == 0.0, "no partial day at start"],
        [clock.date_dict().keys().size() == 3 and clock.date_dict().has("year")
            and clock.date_dict().has("month") and clock.date_dict().has("day"),
            "date_dict uses the same keys as game_state.game_date"],
    ])


func _test_calendar_helpers() -> bool:
    return _expect([
        [Clock.is_leap_year(1936), "1936 is a leap year"],
        [not Clock.is_leap_year(1937), "1937 is not a leap year"],
        [not Clock.is_leap_year(1900), "1900 is not a leap year"],
        [Clock.is_leap_year(2000), "2000 is a leap year"],
        [Clock.days_in_month(1936, 2) == 29, "February 1936 has 29 days"],
        [Clock.days_in_month(1937, 2) == 28, "February 1937 has 28 days"],
        [Clock.days_in_month(1936, 12) == 31, "December has 31 days"],
        [Clock.days_in_month(1936, 0) == 0 and Clock.days_in_month(1936, 13) == 0,
            "impossible months report zero days"],
    ])


func _test_month_rollovers() -> bool:
    var clock = Clock.new()
    clock.set_date(1936, 1, 31)
    var january := _run_seconds(clock, 1.0)
    var january_ok: bool = january == 1 and clock.iso_date() == "1936-02-01"
    clock.set_date(1936, 2, 28)
    _run_seconds(clock, 1.0)
    var leap_day_ok: bool = clock.iso_date() == "1936-02-29"
    _run_seconds(clock, 1.0)
    var march_ok: bool = clock.iso_date() == "1936-03-01"
    clock.set_date(1937, 2, 28)
    _run_seconds(clock, 1.0)
    var non_leap_ok: bool = clock.iso_date() == "1937-03-01"
    return _expect([
        [january_ok, "31 January rolls into 1 February"],
        [leap_day_ok, "28 February 1936 rolls into the leap day"],
        [march_ok, "29 February 1936 rolls into 1 March"],
        [non_leap_ok, "28 February 1937 rolls into 1 March"],
    ])


func _test_year_rollover_and_signals() -> bool:
    var clock = Clock.new()
    var year_events: Array = []
    var month_events: Array = []
    var day_events: Array = []
    clock.year_advanced.connect(func(new_year: int) -> void: year_events.append(new_year))
    clock.month_advanced.connect(
        func(new_year: int, new_month: int) -> void: month_events.append(Vector2i(new_year, new_month))
    )
    clock.day_advanced.connect(func(date: Dictionary) -> void: day_events.append(date))
    clock.set_date(1936, 12, 31)
    _run_seconds(clock, 1.0)
    return _expect([
        [clock.iso_date() == "1937-01-01", "31 December rolls into 1 January (%s)" % clock.iso_date()],
        [year_events == [1937], "the year signal fires once with 1937"],
        [month_events.size() == 1 and month_events[0] == Vector2i(1937, 1),
            "the month signal fires once for January 1937"],
        [day_events.size() == 1 and int(day_events[0]["day"]) == 1, "the day signal carries the new date"],
    ])


## A player who pauses constantly to give orders must still see the calendar move.
func _test_pause_keeps_progress() -> bool:
    var clock = Clock.new()
    clock.set_speed(1)
    clock.set_date(1936, 5, 10)
    var before_pause := _run_seconds(clock, 0.9, 0.05)
    clock.pause()
    var while_paused := _run_seconds(clock, 5.0)
    clock.resume()
    var after_resume := _run_seconds(clock, 0.2)
    var kept: bool = clock.iso_date() == "1936-05-11"
    clock.discard_pending_progress()
    return _expect([
        [before_pause == 0, "0.9 s of a 1.0 s day simulates nothing"],
        [while_paused == 0, "a paused clock simulates no days"],
        [after_resume == 1, "the partial day survives pause and resume (%d)" % after_resume],
        [kept, "the date advanced exactly one day"],
        [clock.day_progress == 0.0, "discard_pending_progress drops the partial day"],
    ])


func _test_speeds() -> bool:
    var clock = Clock.new()
    var rejected: bool = not clock.set_speed(0) and not clock.set_speed(6)
    var unchanged: bool = clock.speed == Clock.DEFAULT_SPEED
    var rates: Array = []
    var days_per_rate: Array = []
    for level in [1, 2, 3, 4, 5]:
        clock.set_speed(level)
        clock.set_date(1936, 6, 1)
        rates.append(clock.seconds_per_day())
        var per_day: float = clock.seconds_per_day()
        var days := 0
        for _index in range(5):
            days += clock.advance(per_day)
        days_per_rate.append(days)
    clock.set_speed(3)
    return _expect([
        [rejected, "speed 0 and 6 are rejected"],
        [unchanged, "a rejected speed leaves the speed unchanged"],
        [rates == [1.0, 0.75, 0.5, 0.3, 0.15], "the five speeds map to their seconds per day (%s)" % [rates]],
        [days_per_rate == [5, 5, 5, 5, 5],
            "one seconds_per_day delta advances one day at every speed (%s)" % [days_per_rate]],
        [is_equal_approx(clock.seconds_per_day(), 0.5), "speed 3 is half a second per day"],
    ])


## Raising the speed must not retroactively convert time already spent, and the
## pending fraction must still finish the day.
func _test_speed_change() -> bool:
    var clock = Clock.new()
    clock.set_speed(1)
    clock.set_date(1936, 7, 1)
    var before: int = clock.advance(0.5)
    clock.set_speed(5)
    var after: int = clock.advance(0.15)
    return _expect([
        [before == 0, "half a day at 1x simulates nothing (%d)" % before],
        [after == 1, "the pending half day plus the new time finishes one day (%d)" % after],
        [clock.iso_date() == "1936-07-02", "the date advanced one day (%s)" % clock.iso_date()],
    ])


## A stall may advance at most one day, at any speed, with no leftover progress.
func _test_stall_clamp() -> bool:
    var clock = Clock.new()
    clock.set_speed(1)
    clock.set_date(1936, 8, 1)
    var at_1x := clock.advance(10.0)
    var date_1x := clock.iso_date()
    clock.set_speed(5)
    clock.set_date(1936, 8, 1)
    var at_5x := clock.advance(10.0)
    var progress_5x: float = clock.day_progress
    return _expect([
        [at_1x == 1, "a ten second stall at 1x advances one day (%d)" % at_1x],
        [date_1x == "1936-08-02", "the 1x stall lands one day later (%s)" % date_1x],
        [at_5x == 1, "a ten second stall at 5x advances one day (%d)" % at_5x],
        [progress_5x == 0.0, "the 5x stall leaves no extra progress (%s)" % progress_5x],
    ])


func _test_frame_chunking() -> bool:
    var fine = Clock.new()
    var coarse = Clock.new()
    fine.set_speed(4)
    coarse.set_speed(4)
    for _index in range(180):
        fine.advance(1.0 / 60.0)
    for _index in range(30):
        coarse.advance(0.1)
    var exact_a = Clock.new()
    var exact_b = Clock.new()
    exact_a.set_speed(3)
    exact_b.set_speed(3)
    for _index in range(12):
        exact_a.advance(0.25)
    for _index in range(6):
        exact_b.advance(0.5)
    return _expect([
        [absi(fine.elapsed_days - coarse.elapsed_days) <= 1,
            "60 Hz and 10 Hz frames agree within one day at 4x (%d / %d)"
            % [fine.elapsed_days, coarse.elapsed_days]],
        [absi(fine.elapsed_days - 10) <= 1, "3 s at 4x is 10 days within one (%d)" % fine.elapsed_days],
        [exact_a.elapsed_days == 6 and exact_b.elapsed_days == 6,
            "chunk size does not change the exact count (12x0.25 vs 6x0.5 -> %d / %d)"
            % [exact_a.elapsed_days, exact_b.elapsed_days]],
    ])


func _test_determinism() -> bool:
    var first_run = Clock.new()
    var second_run = Clock.new()
    for run_clock in [first_run, second_run]:
        run_clock.set_speed(4)
        for _index in range(500):
            run_clock.advance(0.03)
    return _expect([
        [first_run.iso_date() == second_run.iso_date(), "two identical runs reach the same date"],
        [first_run.elapsed_days == second_run.elapsed_days, "two identical runs count the same days"],
        [first_run.elapsed_days > 0, "the determinism run simulated days"],
    ])


func _test_long_run() -> bool:
    var clock = Clock.new()
    clock.set_speed(5)
    var per_day: float = clock.seconds_per_day()
    for _index in range(366):
        clock.advance(per_day)
    return _expect([
        [clock.iso_date() == "1937-01-01", "366 days from 1936-01-01 reach 1937-01-01 (%s)" % clock.iso_date()],
        [clock.elapsed_days == 366, "366 days are counted (%d)" % clock.elapsed_days],
    ])


func _test_guard_rails() -> bool:
    var clock = Clock.new()
    clock.set_speed(1)
    clock.set_date(1936, 9, 1)
    var nan_result: int = clock.advance(NAN)
    var inf_result: int = clock.advance(INF)
    var negative: int = clock.advance(-1.0)
    var zero: int = clock.advance(0.0)
    var progress_clean: bool = clock.day_progress == 0.0
    var days := _run_seconds(clock, 1.0)
    var reported: int = clock.days_last_advance
    var reset_report: int = clock.advance(0.0)
    return _expect([
        [nan_result == 0, "a NaN delta is ignored"],
        [inf_result == 0, "an infinite delta is ignored"],
        [negative == 0, "a negative delta is ignored"],
        [zero == 0, "a zero delta is ignored"],
        [progress_clean, "invalid deltas leave the progress untouched"],
        [days == 1 and reported == 1, "days_last_advance reports the last frame (%d)" % reported],
        [reset_report == 0 and clock.days_last_advance == 0, "days_last_advance resets each call"],
    ])


## A listener that moves the date inside a signal must win, and the clock must
## stop applying days for that frame.
func _test_reentrancy() -> bool:
    var clock = Clock.new()
    clock.set_speed(1)
    clock.set_start_date(1936, 10, 1)
    var moved := func(_date: Dictionary) -> void:
        clock.set_date(1936, 11, 20)
    clock.day_advanced.connect(moved)
    var applied: int = clock.advance(1.0)
    clock.day_advanced.disconnect(moved)
    return _expect([
        [applied == 1, "one day was applied (%d)" % applied],
        [clock.iso_date() == "1936-11-20", "a listener that moves the date wins (%s)" % clock.iso_date()],
        [clock.elapsed_days == 50, "elapsed_days follows the moved date (%d)" % clock.elapsed_days],
    ])


func _test_save_round_trip() -> bool:
    var saved = Clock.new()
    saved.set_start_date(1939, 9, 1)
    saved.set_speed(4)
    saved.pause()
    saved.set_date(1940, 2, 28)
    var payload: Dictionary = JSON.parse_string(JSON.stringify(saved.to_dict()))
    var restored = Clock.new()
    var accepted: bool = restored.apply_dict(payload)
    return _expect([
        [accepted, "a valid payload is accepted"],
        [restored.iso_date() == "1940-02-28", "the restored date matches (%s)" % restored.iso_date()],
        [restored.speed == 4 and restored.paused, "the restored speed and pause state match"],
        [restored.start_year == 1939 and restored.start_month == 9 and restored.start_day == 1,
            "the restored scenario start matches"],
        [restored.elapsed_days == 180, "elapsed_days is derived from the dates (%d)" % restored.elapsed_days],
    ])


func _test_damaged_payloads() -> bool:
    var guarded = Clock.new()
    guarded.set_date(1941, 6, 15)
    var elapsed_before: int = guarded.elapsed_days
    var damaged: Array = [
        {"year": 1941, "month": 13, "day": 1},
        {"year": 1941, "month": 6, "day": 32},
        {"year": 0, "month": 6, "day": 1},
        {"year": 1941, "month": 6, "day": 15, "speed": 9},
        {"year": 1930, "month": 1, "day": 1},
        {"year": "abc", "month": 6, "day": 1},
        {"year": 1937, "month": 2, "day": 29},
        {"year": 1941, "month": 6, "day": 15, "paused": "false"},
        {"year": 1941, "month": 6, "day": 15, "elapsed_days": "abc"},
        {"year": 1941, "month": 6, "day": 15, "elapsed_days": -5},
        {"year": 1941, "month": 6, "day": 15, "elapsed_days": 12.5},
        {"year": 1941, "month": 6, "day": 15, "start_year": 1945},
    ]
    var all_rejected := true
    for payload in damaged:
        if guarded.apply_dict(payload):
            all_rejected = false
            break
    var stale = Clock.new()
    stale.set_date(1937, 3, 1)
    var stale_accepted: bool = stale.apply_dict({"year": 1936, "month": 2, "day": 1, "elapsed_days": 425})
    return _expect([
        [all_rejected, "every damaged payload is rejected"],
        [guarded.iso_date() == "1941-06-15", "rejected payloads leave the date untouched (%s)"
            % guarded.iso_date()],
        [guarded.elapsed_days == elapsed_before, "rejected payloads leave elapsed_days untouched"],
        [stale_accepted and stale.elapsed_days == 31,
            "a stale elapsed_days is recomputed from the date (%d)" % stale.elapsed_days],
    ])


func _test_game_state_compatibility() -> bool:
    var game_state = GameState.new()
    var compatible = Clock.new()
    compatible.set_date(1937, 3, 1)
    game_state.game_date = compatible.date_dict()
    var state_payload: Dictionary = game_state.to_dict()
    var stored: Dictionary = state_payload["game_date"]
    var reloaded = GameState.new()
    reloaded.apply_dict(state_payload, {}, {})
    var rebuilt = Clock.new()
    var accepted: bool = rebuilt.apply_dict(reloaded.game_date)
    return _expect([
        [int(stored["year"]) == 1937 and int(stored["month"]) == 3 and int(stored["day"]) == 1,
            "game_state stores the clock date without a format change"],
        [int(reloaded.game_date["year"]) == 1937, "game_state reloads the stored date"],
        [accepted, "a clock can be rebuilt from the existing game_date payload"],
        [rebuilt.iso_date() == "1937-03-01", "the rebuilt clock matches the save (%s)" % rebuilt.iso_date()],
    ])


func _test_scenario_start() -> bool:
    var clock = Clock.new()
    var accepted: bool = clock.set_start_date(1939, 8, 24)
    var on_start: bool = clock.iso_date() == "1939-08-24"
    var bad_start: bool = clock.set_start_date(1939, 2, 30)
    var bad_date: bool = clock.set_date(1939, 2, 29)
    var before_start: bool = clock.set_date(1938, 1, 1)
    clock.reset()
    return _expect([
        [accepted, "a scenario start date is accepted"],
        [on_start, "the clock sits on the scenario start"],
        [not bad_start, "an impossible start date is rejected"],
        [not bad_date, "29 February is rejected in a non-leap year"],
        [not before_start, "a date before the scenario start is rejected"],
        [clock.iso_date() == "1936-01-01" and clock.elapsed_days == 0 and not clock.paused,
            "reset returns the clock to the default start"],
    ])


## Pausing to give orders must not lose time: fifty pause/resume cycles at 1x
## still add up to fifty days, and a long pause cannot burst on resume.
func _test_pause_resume_cycles() -> bool:
    var clock = Clock.new()
    clock.set_speed(1)
    clock.set_date(1936, 3, 1)
    var elapsed_at_start: int = clock.elapsed_days
    for _cycle in range(50):
        clock.advance(0.5)
        clock.pause()
        clock.resume()
        clock.advance(0.5)
    var added: int = clock.elapsed_days - elapsed_at_start
    var date_ok: bool = clock.iso_date() == "1936-04-20"
    clock.pause()
    var paused_days: int = clock.advance(600.0)
    clock.resume()
    var resumed_days: int = clock.advance(600.0)
    return _expect([
        [added == 50, "fifty pause/resume cycles add fifty days (%d)" % added],
        [date_ok, "fifty days from 1 March 1936 land on 20 April (%s)" % clock.iso_date()],
        [paused_days == 0, "a paused clock ignores a ten minute delta (%d)" % paused_days],
        [resumed_days == 1, "resuming after ten minutes advances one day, not ten (%d)" % resumed_days],
    ])


## Saving and reloading mid-day must not throw the partial day away, otherwise a
## player who saves every second never sees a new day.
func _test_partial_day_survives_save() -> bool:
    var clock = Clock.new()
    clock.set_speed(1)
    clock.set_date(1936, 5, 20)
    clock.advance(0.9)
    var progress_before: float = clock.day_progress
    var payload: Dictionary = JSON.parse_string(JSON.stringify(clock.to_dict()))
    var restored = Clock.new()
    var accepted: bool = restored.apply_dict(payload)
    var restored_progress: float = restored.day_progress
    var finished: int = restored.advance(0.1)
    return _expect([
        [is_equal_approx(progress_before, 0.9), "0.9 of a day is pending before the save (%s)" % progress_before],
        [accepted, "a payload carrying the partial day is accepted"],
        [is_equal_approx(restored_progress, 0.9), "the partial day survives the save (%s)" % restored_progress],
        [finished == 1, "0.1 s after the load finishes the day (%d)" % finished],
        [restored.iso_date() == "1936-05-21", "the loaded clock advances one day (%s)" % restored.iso_date()],
    ])


## Damaged time values must be rejected, never silently truncated.
func _test_bad_time_values() -> bool:
    var guarded = Clock.new()
    guarded.set_date(1942, 4, 10)
    var before: String = guarded.iso_date()
    var damaged: Array = [
        {"year": 1942.5, "month": 4, "day": 10},
        {"year": "1942", "month": 4, "day": 10},
        {"year": 1942, "month": 4.5, "day": 10},
        {"year": 1942, "month": 4, "day": 10.5},
        {"year": 1942, "month": 4, "day": 10, "start_year": 1941.5},
        {"year": 1942, "month": 4, "day": 10, "speed": 2.5},
        {"year": 1942, "month": 4, "day": 10, "speed": "2"},
        {"year": 1942, "month": 4, "day": 10, "day_progress": 1.0},
        {"year": 1942, "month": 4, "day": 10, "day_progress": -0.1},
        {"year": 1942, "month": 4, "day": 10, "day_progress": "half"},
        {"year": 1942, "month": 4, "day": 10, "day_progress": NAN},
    ]
    var all_rejected := true
    for payload in damaged:
        if guarded.apply_dict(payload):
            all_rejected = false
            break
    var legacy = Clock.new()
    var legacy_accepted: bool = legacy.apply_dict({"year": 1936, "month": 3, "day": 1})
    return _expect([
        [all_rejected, "fractional, textual and out-of-range time values are rejected"],
        [guarded.iso_date() == before, "rejected values leave the date untouched (%s)" % guarded.iso_date()],
        [legacy_accepted and legacy.day_progress == 0.0,
            "a payload without day_progress still loads with no partial day"],
    ])


## A listener that pauses the clock inside day_advanced must leave it paused, must
## see the day counter for the day being applied, and must leave no stray progress.
func _test_pause_inside_signal() -> bool:
    var clock = Clock.new()
    clock.set_speed(1)
    clock.set_date(1936, 2, 10)
    var seen_in_signal: Array = []
    var pauser := func(_date: Dictionary) -> void:
        seen_in_signal.append(clock.days_last_advance)
        clock.pause()
    clock.day_advanced.connect(pauser)
    var applied: int = clock.advance(1.0)
    clock.day_advanced.disconnect(pauser)
    var paused_after: bool = clock.paused
    var progress_after: float = clock.day_progress
    var next_frame: int = clock.advance(1.0)
    return _expect([
        [applied == 1, "the day is applied before the listener pauses (%d)" % applied],
        [paused_after, "a listener can pause the clock from inside the signal"],
        [progress_after == 0.0, "pausing inside the signal leaves no stray progress (%s)" % progress_after],
        [seen_in_signal == [1],
            "the listener sees days_last_advance for the day being applied (%s)" % [seen_in_signal]],
        [next_frame == 0, "a paused clock ignores the next frame (%d)" % next_frame],
        [clock.iso_date() == "1936-02-11", "the date advanced once (%s)" % clock.iso_date()],
    ])


## set_date() and apply_dict() must accept and reject the same dates, and derive
## the same elapsed_days, so a save cannot reach a state the setter refuses.
func _test_date_rule_consistency() -> bool:
    var via_setter = Clock.new()
    var via_payload = Clock.new()
    var setter_ok: bool = via_setter.set_date(1937, 6, 15)
    var payload_ok: bool = via_payload.apply_dict({"year": 1937, "month": 6, "day": 15})
    var same_elapsed: bool = via_setter.elapsed_days == via_payload.elapsed_days
    var setter_rejects_start := not via_setter.set_date(1935, 12, 31)
    var payload_rejects_start := not via_payload.apply_dict({"year": 1935, "month": 12, "day": 31})
    var setter_rejects_leap := not via_setter.set_date(1937, 2, 29)
    var payload_rejects_leap := not via_payload.apply_dict({"year": 1937, "month": 2, "day": 29})
    var scenario = Clock.new()
    scenario.set_start_date(1939, 8, 24)
    var scenario_rejects := not scenario.set_date(1939, 8, 23)
    var scenario_payload_rejects := not scenario.apply_dict({"year": 1939, "month": 8, "day": 23})
    return _expect([
        [setter_ok and payload_ok, "both paths accept the same valid date"],
        [same_elapsed, "both paths derive the same elapsed_days (%d vs %d)"
            % [via_setter.elapsed_days, via_payload.elapsed_days]],
        [setter_rejects_start and payload_rejects_start,
            "both paths reject a date before the scenario start"],
        [setter_rejects_leap and payload_rejects_leap,
            "both paths reject 29 February in a non-leap year"],
        [scenario_rejects and scenario_payload_rejects,
            "a custom scenario start blocks both paths equally"],
    ])
