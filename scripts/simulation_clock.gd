extends RefCounted
## Simulation clock: the game date, pause state and speed.
##
## One tick is one game day. Nothing here touches the scene tree, so the clock can
## be tested headless and saved with the rest of the game state.
##
## Date arithmetic is Gregorian with leap years. The start date and the
## `date_dict()` key names match `game_state.game_date`, so the existing save
## payload already has a place for the date and needs no format change.
##
## Signal order when a day crosses a month or year boundary:
## `year_advanced` (if the year changed), then `month_advanced` (if the month
## changed), then `day_advanced`. A listener that pauses the clock or moves the
## date inside a signal stops any remaining days of that frame.
##
## Deliberate scope: days are the smallest unit for now. Hours would multiply
## every later system's state churn by 24 for no gameplay gain at this scope.
##
## A3 note: `game_state.apply_dict()` still clamps the day to 1..31 and does not
## persist `speed`, `paused` or the scenario start. Aligning the save schema with
## those fields belongs to A3.

signal day_advanced(date: Dictionary)
signal month_advanced(year: int, month: int)
signal year_advanced(year: int)

const START_YEAR := 1936
const START_MONTH := 1
const START_DAY := 1
const MIN_SPEED := 1
const MAX_SPEED := 5
const DEFAULT_SPEED := 2
## Real seconds per simulated day at each speed; index 0 is unused.
## 1x is one day per second (about six minutes per year), 5x is about one minute.
const SECONDS_PER_DAY: Array[float] = [0.0, 1.0, 0.75, 0.5, 0.3, 0.15]
## A stalled or backgrounded frame may advance at most this many days, whatever
## the speed. Expressed in days, not seconds, so 5x cannot turn one hitch into
## nearly two days.
const MAX_DAYS_PER_FRAME := 1.0
const MONTH_DAYS: Array[int] = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]

var start_year := START_YEAR
var start_month := START_MONTH
var start_day := START_DAY
var year := START_YEAR
var month := START_MONTH
var day := START_DAY
var speed := DEFAULT_SPEED
var paused := false
## Days simulated since the scenario start date. Derived from the date, never
## trusted from a save payload.
var elapsed_days := 0
## Days advanced by the most recent `advance()` call, for the UI and for tests.
var days_last_advance := 0
## Fraction (0..1) of the next day that has already been simulated. Stored as a
## day fraction rather than real seconds so a speed change cannot retroactively
## convert time already spent.
var day_progress := 0.0
## Bumped whenever the date, the pause state or the scenario start changes, so
## `advance()` can stop when a signal listener intervenes.
var generation := 0


static func is_leap_year(candidate: int) -> bool:
    return candidate % 4 == 0 and (candidate % 100 != 0 or candidate % 400 == 0)


static func days_in_month(candidate_year: int, candidate_month: int) -> int:
    if candidate_month < 1 or candidate_month > 12:
        return 0
    if candidate_month == 2 and is_leap_year(candidate_year):
        return 29
    return MONTH_DAYS[candidate_month - 1]


## Day number of a date counted from 0001-01-01, so dates can be compared and
## subtracted. Valid for years >= 1, which is every date this game can reach.
static func absolute_day_of(candidate_year: int, candidate_month: int, candidate_day: int) -> int:
    var previous_year := candidate_year - 1
    var days := 365 * previous_year + previous_year / 4 - previous_year / 100 + previous_year / 400
    for index in range(candidate_month - 1):
        days += days_in_month(candidate_year, index + 1)
    return days + candidate_day


func reset() -> void:
    start_year = START_YEAR
    start_month = START_MONTH
    start_day = START_DAY
    year = START_YEAR
    month = START_MONTH
    day = START_DAY
    speed = DEFAULT_SPEED
    paused = false
    elapsed_days = 0
    days_last_advance = 0
    day_progress = 0.0
    generation += 1


func set_start_date(new_year: int, new_month: int, new_day: int) -> bool:
    """Move the scenario start and put the clock on it. Used by scenario setup."""
    if not _is_valid_date(new_year, new_month, new_day):
        return false
    start_year = new_year
    start_month = new_month
    start_day = new_day
    year = new_year
    month = new_month
    day = new_day
    elapsed_days = 0
    days_last_advance = 0
    day_progress = 0.0
    generation += 1
    return true


## Move the current date without touching the scenario start. Dates before the
## scenario start are rejected and `elapsed_days` is recomputed, so the clock stays
## consistent with what `to_dict()` would produce.
func set_date(new_year: int, new_month: int, new_day: int) -> bool:
    if not _is_valid_date(new_year, new_month, new_day):
        return false
    var candidate := absolute_day_of(new_year, new_month, new_day)
    if candidate < absolute_start_day():
        return false
    year = new_year
    month = new_month
    day = new_day
    elapsed_days = candidate - absolute_start_day()
    day_progress = 0.0
    days_last_advance = 0
    generation += 1
    return true


func set_speed(level: int) -> bool:
    if level < MIN_SPEED or level > MAX_SPEED:
        return false
    speed = level
    return true


## Pausing keeps the partial day: a player who pauses every second to give orders
## must still see the calendar move. Only `discard_pending_progress()` throws the
## partial day away.
func set_paused(value: bool) -> void:
    paused = value
    generation += 1


func pause() -> void:
    set_paused(true)


func resume() -> void:
    set_paused(false)


func toggle_pause() -> void:
    set_paused(not paused)


## Drops the fraction of a day that was already simulated, for a hard reset or a
## load. Not called by pause, resume or toggle.
func discard_pending_progress() -> void:
    day_progress = 0.0


func seconds_per_day() -> float:
    return SECONDS_PER_DAY[clampi(speed, MIN_SPEED, MAX_SPEED)]


## Advances the clock by real time and returns how many game days passed.
func advance(delta_seconds: float) -> int:
    days_last_advance = 0
    if paused or delta_seconds <= 0.0 or not is_finite(delta_seconds):
        return 0

    day_progress += minf(delta_seconds / seconds_per_day(), MAX_DAYS_PER_FRAME)
    var whole_days := int(day_progress)
    if whole_days <= 0:
        return 0

    var generation_before := generation
    var applied := 0
    for _index in range(whole_days):
        day_progress -= 1.0
        applied += 1
        # Listeners read the running count, so it must be current before the signal.
        days_last_advance = applied
        _advance_one_day()
        if paused or generation != generation_before:
            break
    return applied


func _advance_one_day() -> void:
    day += 1
    elapsed_days += 1
    if day > days_in_month(year, month):
        day = 1
        month += 1
        if month > 12:
            month = 1
            year += 1
            year_advanced.emit(year)
        month_advanced.emit(year, month)
    day_advanced.emit(date_dict())


func _is_valid_date(candidate_year: int, candidate_month: int, candidate_day: int) -> bool:
    if candidate_year < 1:
        return false
    if candidate_month < 1 or candidate_month > 12:
        return false
    return candidate_day >= 1 and candidate_day <= days_in_month(candidate_year, candidate_month)


## The date in the exact shape `game_state.game_date` already uses.
func date_dict() -> Dictionary:
    return {"year": year, "month": month, "day": day}


func absolute_day() -> int:
    return absolute_day_of(year, month, day)


func absolute_start_day() -> int:
    return absolute_day_of(start_year, start_month, start_day)


func iso_date() -> String:
    return "%04d-%02d-%02d" % [year, month, day]


func to_dict() -> Dictionary:
    return {
        "year": year,
        "month": month,
        "day": day,
        "speed": speed,
        "paused": paused,
        "elapsed_days": elapsed_days,
        "day_progress": day_progress,
        "start_year": start_year,
        "start_month": start_month,
        "start_day": start_day,
    }


## Restores the clock from `to_dict()` output. A damaged payload is rejected and
## leaves the clock untouched, so a bad save cannot move the game to 1936-13-45.
##
## `elapsed_days` is always derived from the dates. A stored value is only
## validated (a non-negative whole number), never trusted, so a stale save cannot
## desynchronise the counter from the calendar. The partial day is saved as
## `day_progress`: without it, a player who saves and reloads every second would
## never advance a day.
func apply_dict(data: Dictionary) -> bool:
    if not _payload_problem(data).is_empty():
        return false

    year = int(data.get("year", year))
    month = int(data.get("month", month))
    day = int(data.get("day", day))
    speed = int(data.get("speed", speed))
    start_year = int(data.get("start_year", start_year))
    start_month = int(data.get("start_month", start_month))
    start_day = int(data.get("start_day", start_day))
    paused = bool(data.get("paused", paused))
    day_progress = float(data.get("day_progress", 0.0))
    elapsed_days = absolute_day() - absolute_start_day()
    days_last_advance = 0
    generation += 1
    return true


## Empty string when the payload is usable, otherwise the reason it is not.
func _payload_problem(data: Dictionary) -> String:
    var date_problem := _date_problem(data)
    if not date_problem.is_empty():
        return date_problem
    return _state_problem(data)


func _date_problem(data: Dictionary) -> String:
    for field in ["year", "month", "day", "start_year", "start_month", "start_day"]:
        if not _is_whole_number(data.get(field, 1)):
            return "date fields must be whole numbers"
    var candidate_year := int(data.get("year", year))
    var candidate_month := int(data.get("month", month))
    var candidate_day := int(data.get("day", day))
    var start_candidate := [
        int(data.get("start_year", start_year)),
        int(data.get("start_month", start_month)),
        int(data.get("start_day", start_day)),
    ]
    if not _is_valid_date(candidate_year, candidate_month, candidate_day):
        return "invalid date"
    if not _is_valid_date(start_candidate[0], start_candidate[1], start_candidate[2]):
        return "invalid scenario start"
    var candidate_absolute := absolute_day_of(candidate_year, candidate_month, candidate_day)
    if candidate_absolute < absolute_day_of(start_candidate[0], start_candidate[1], start_candidate[2]):
        return "date before the scenario start"
    return ""


func _state_problem(data: Dictionary) -> String:
    var raw_speed = data.get("speed", speed)
    if not _is_whole_number(raw_speed):
        return "speed must be a whole number"
    var candidate_speed := int(raw_speed)
    if candidate_speed < MIN_SPEED or candidate_speed > MAX_SPEED:
        return "speed outside 1..5"
    # GDScript's bool("false") is true, so a non-bool payload must be rejected
    # instead of coerced.
    if not data.get("paused", paused) is bool:
        return "paused must be a boolean"
    if not _is_valid_elapsed(data.get("elapsed_days", null)):
        return "elapsed_days must be a non-negative whole number"
    if not _is_valid_progress(data.get("day_progress", null)):
        return "day_progress must be a fraction in [0, 1)"
    return ""


func _is_valid_elapsed(value) -> bool:
    if value == null:
        return true
    if value is bool or not (value is int or value is float):
        return false
    var number := float(value)
    return is_finite(number) and number >= 0.0 and number == floor(number)


func _is_whole_number(value) -> bool:
    if value is bool:
        return false
    if value is int:
        return true
    if value is float:
        return is_finite(value) and value == floor(value)
    return false


func _is_valid_progress(value) -> bool:
    if value == null:
        return true
    if value is bool or not (value is int or value is float):
        return false
    var number := float(value)
    return is_finite(number) and number >= 0.0 and number < 1.0
