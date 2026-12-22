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
## Deliberate scope: days are the smallest unit for now. Hours would multiply
## every later system's state churn by 24 for no gameplay gain at this scope.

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
## A stalled or backgrounded frame must not fast-forward the game: the part of a
## delta above this is discarded instead of being simulated as a burst.
const MAX_FRAME_DELTA := 0.25
const MONTH_DAYS: Array[int] = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]

var start_year := START_YEAR
var start_month := START_MONTH
var start_day := START_DAY
var year := START_YEAR
var month := START_MONTH
var day := START_DAY
var speed := DEFAULT_SPEED
var paused := false
## Days simulated since the scenario start date.
var elapsed_days := 0
## Days advanced by the most recent `advance()` call, for the UI and for tests.
var days_last_advance := 0
## Fraction (0..1) of the next day that has already been simulated. Stored as a
## day fraction rather than real seconds so a speed change cannot retroactively
## convert time already spent.
var day_progress := 0.0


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
    return true


func set_date(new_year: int, new_month: int, new_day: int) -> bool:
    """Move the current date without touching the scenario start."""
    if not _is_valid_date(new_year, new_month, new_day):
        return false
    year = new_year
    month = new_month
    day = new_day
    day_progress = 0.0
    return true


func set_speed(level: int) -> bool:
    if level < MIN_SPEED or level > MAX_SPEED:
        return false
    speed = level
    return true


func set_paused(value: bool) -> void:
    paused = value
    day_progress = 0.0


func pause() -> void:
    set_paused(true)


func resume() -> void:
    set_paused(false)


func toggle_pause() -> void:
    set_paused(not paused)


func seconds_per_day() -> float:
    return SECONDS_PER_DAY[clampi(speed, MIN_SPEED, MAX_SPEED)]


## Advances the clock by real time and returns how many game days passed.
func advance(delta_seconds: float) -> int:
    days_last_advance = 0
    if paused or delta_seconds <= 0.0:
        return 0

    day_progress += minf(delta_seconds, MAX_FRAME_DELTA) / seconds_per_day()
    var whole_days := int(day_progress)
    if whole_days <= 0:
        return 0

    day_progress -= float(whole_days)
    for _index in range(whole_days):
        _advance_one_day()
    days_last_advance = whole_days
    return whole_days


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
        "start_year": start_year,
        "start_month": start_month,
        "start_day": start_day,
    }


## Restores the clock from `to_dict()` output. Invalid payloads are rejected and
## leave the clock untouched, so a damaged save cannot move the game to 1936-13-45.
func apply_dict(data: Dictionary) -> bool:
    var candidate_year := int(data.get("year", year))
    var candidate_month := int(data.get("month", month))
    var candidate_day := int(data.get("day", day))
    var candidate_speed := int(data.get("speed", speed))
    var candidate_start_year := int(data.get("start_year", start_year))
    var candidate_start_month := int(data.get("start_month", start_month))
    var candidate_start_day := int(data.get("start_day", start_day))

    if not _is_valid_date(candidate_year, candidate_month, candidate_day):
        return false
    if not _is_valid_date(candidate_start_year, candidate_start_month, candidate_start_day):
        return false
    if candidate_speed < MIN_SPEED or candidate_speed > MAX_SPEED:
        return false
    if absolute_day_of(candidate_year, candidate_month, candidate_day) < absolute_day_of(
            candidate_start_year, candidate_start_month, candidate_start_day
    ):
        return false

    year = candidate_year
    month = candidate_month
    day = candidate_day
    speed = candidate_speed
    start_year = candidate_start_year
    start_month = candidate_start_month
    start_day = candidate_start_day
    paused = bool(data.get("paused", paused))
    elapsed_days = maxi(
        int(data.get("elapsed_days", elapsed_days)),
        absolute_day() - absolute_start_day()
    )
    days_last_advance = 0
    day_progress = 0.0
    return true
