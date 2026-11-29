extends RefCounted
## One frequency policy, shared across game modes and fullscreen placements.
const LIMITS := {"completed_runs":2,"active_seconds":120.0,"per_session":2,"per_day":4,"free_campaign_levels":3,"rewarded_cooldown_seconds":60.0}
static func skip_reason(state: Dictionary, session_count: int, context: Dictionary, plus: bool) -> String:
	if plus: return "Neon Plus"
	if not context.get("boundary","") in ["campaign_win_next","campaign_retry","classic_retry","time_retry"]: return "niewłaściwe przejście / outside result boundary"
	if context.boundary.begins_with("campaign") and (int(context.get("source_level",0))<=int(LIMITS.free_campaign_levels) or int(context.get("next_level",0))<=int(LIMITS.free_campaign_levels)): return "samouczek / tutorial (poziomy 1–3)"
	if int(state.completed)<int(LIMITS.completed_runs): return "za mało partii / not enough completed runs"
	if float(state.active_seconds)<float(LIMITS.active_seconds): return "za mało czasu / not enough active time"
	if session_count>=int(LIMITS.per_session): return "limit sesji / session cap"
	if int(state.daily_automatic)+state.reservations.size()>=int(LIMITS.per_day): return "limit dzienny / daily cap"
	return ""
static func eligible(state: Dictionary, session_count: int, context: Dictionary, plus: bool) -> bool:
	return skip_reason(state,session_count,context,plus).is_empty()
static func defaults() -> Dictionary:
	return {"active_seconds":0.0,"completed":0,"completed_ids":[],"day":"","daily_automatic":0,"reservations":[],"followup":{},"metrics":{"automatic":0,"rescue":0,"hammer_restart":0,"daily_double":0,"pack":0,"other":0,"first_moves":0,"left_without_move":0,"skipped_not_ready":0,"daily_double_offers":0,"daily_double_clicks":0,"daily_double_awards":0},"daily_double":{}}
static func valid(data: Variant) -> bool:
	if not data is Dictionary: return false
	if not data.get("last_skip","") is String or str(data.get("last_skip","")).length()>16384: return false
	for key in ["active_seconds","completed","daily_automatic"]:
		var value=data.get(key)
		if not (value is float or value is int) or not is_finite(float(value)) or value<0 or value>1000000000: return false
	if not data.get("day") is String or not data.get("completed_ids") is Array or data.completed_ids.size()>256: return false
	for id in data.completed_ids:
		if not id is String or id.is_empty() or id.length()>128: return false
	if not data.get("reservations") is Array or data.reservations.size()>100: return false
	for id in data.reservations:
		if not id is String or id.length()!=32 or not id.is_valid_hex_number(): return false
	var follow=data.get("followup")
	if not follow is Dictionary: return false
	if not follow.is_empty():
		if not follow.get("id") is String or not follow.get("run") is String or not follow.get("mode") is String: return false
		if not (follow.get("level") is float or follow.get("level") is int): return false
	if not data.get("metrics") is Dictionary: return false
	for key in defaults().metrics:
		var value=data.metrics.get(key)
		if not (value is int or value is float) or not is_finite(float(value)) or value<0 or value>1000000000: return false
	if not data.get("daily_double") is Dictionary or data.daily_double.size()>50000: return false
	for day in data.daily_double:
		var reward=data.daily_double[day]
		if not day is String or not reward is Dictionary or reward.get("amount")!=80: return false
		if reward.has("request") and (not reward.request is String or reward.request.length()!=32 or not reward.request.is_valid_hex_number()): return false
		for key in ["claimed","offered"]:
			if not reward.get(key) is bool: return false
	return true
