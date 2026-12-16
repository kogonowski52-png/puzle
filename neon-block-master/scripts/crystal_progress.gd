extends RefCounted

const WEEK_TARGET := 5
const SEASON_TARGET := 5
const REWARDS := {"weekly":60,"chapter":50,"streak":80,"season":75}

static func defaults() -> Dictionary:
	return {"week":0,"week_runs":0,"week_claimed":false,"streak":0,"best_streak":0,"chapter_claimed":false,"streak_claimed":false,"ad_chest_day":"","season_claimed":""}

static func valid(data: Variant) -> bool:
	if not data is Dictionary: return false
	var season = data.get("season_claimed","")
	if not season is String or (not season.is_empty() and season.length()!=7): return false
	var chest_day = data.get("ad_chest_day","")
	if not chest_day is String or (not chest_day.is_empty() and chest_day.length()!=10): return false
	for key in ["week","week_runs","streak","best_streak"]:
		var value = data.get(key)
		if not (value is int or value is float) or not is_finite(float(value)) or int(value)!=value or value<0 or value>1000000000: return false
	for key in ["week_claimed","streak_claimed","chapter_claimed"]:
		if not data.get(key) is bool: return false
	return true

static func day_index(date: String) -> int:
	return int(Time.get_unix_time_from_datetime_string(date+"T00:00:00")/86400)

static func week_index(date: String) -> int:
	return floori(float(day_index(date)+3)/7.0)
