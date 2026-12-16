extends Node
## Recoverable atomic JSON saves, no external services.
const BoosterRules=preload("res://scripts/booster_rules.gd")
const Board = preload("res://scripts/board.gd")
const Campaign = preload("res://scripts/campaign.gd")
const AdPolicy = preload("res://scripts/ad_policy.gd")
const Catalog = preload("res://scripts/product_catalog.gd")
const Progress = preload("res://scripts/crystal_progress.gd")
const PATH := "user://progress.json"
var data: Dictionary
var save_ok := true

func defaults() -> Dictionary:
	return {"version":1,"tactical":BoosterRules.inventory_defaults(),"booster_metrics":BoosterRules.metrics_defaults(),"purchase_metrics":{},"monetization":AdPolicy.defaults(),"coins":0,"crystals":0,"crystal_progress":Progress.defaults(),"themes":["neon"],"theme":"neon","effects":["spark"],"effect":"spark",
		"settings":{"sound":true,"music":true,"vibration":true,"language":"pl"},
		"best":{"classic":0,"time":0,"daily":0},"stats":{"games":0,"moves":0,"lines":0,"points":0},
		"daily":{},"login":"","session":{},"ad_free":false,"lab_charges":0,"result_bonus":{},"age_band":"unknown","age_choice_made":false,
		"boosts":{"hammer":1,"shuffle":2},"boost_receipts":[],"neon_plus":false,"billing_receipts":[],"tutorial_done":false,"campaign":{"next":1,"completed":[],"session":{},"stars":{}},"tester":{"levels":{},"rescue":{"offers":0,"clicks":0,"shown":0,"awarded":0,"available_offers":0},"hammer_restart":{"offers":0,"clicks":0,"shown":0,"awarded":0}}}

func _ready() -> void:
	load_data()

func validate(value: Variant) -> bool:
	if not value is Dictionary or value.get("version",0) != 1: return false
	if not value.get("coins") is float and not value.get("coins") is int: return false
	if value.coins < 0 or value.coins > 1000000000: return false
	var crystals = value.get("crystals",0)
	if not _number(crystals) or int(crystals)!=crystals: return false
	for k in ["themes","effects"]:
		if not value.get(k) is Array or value[k].size() > 20: return false
		for entry in value[k]:
			if not entry is String: return false
	if not (value.get("theme") in ["neon","aurora","sunset","plasma","cyber_galaxy","ion","tidal"] or Catalog.PREMIUM_THEMES.has(value.get("theme"))): return false
	if not value.get("effect") in ["spark","orbit","nova"]: return false
	if not value.theme in value.themes or not value.effect in value.effects: return false
	for k in ["settings","best","stats","daily","session"]:
		if not value.get(k) is Dictionary: return false
	for k in ["sound","music","vibration"]:
		if not value.settings.get(k) is bool: return false
	if not value.settings.get("language") in ["pl","en"]: return false
	if not value.settings.get("reduced_motion",false) is bool: return false
	for k in ["classic","time","daily"]:
		if not _number(value.best.get(k)): return false
	for k in ["games","moves","lines","points"]:
		if not _number(value.stats.get(k)): return false
	for k in value.daily:
		if not k is String or not value.daily[k] is bool: return false
	if not value.get("login") is String or not value.get("ad_free") is bool: return false
	if not Progress.valid(value.get("crystal_progress",Progress.defaults())): return false
	if not value.get("age_band","unknown") in ["unknown","under_13","13_15","16_17","18_plus"]: return false
	if not value.get("age_choice_made",false) is bool: return false
	var tactical=value.get("tactical",BoosterRules.inventory_defaults())
	if not tactical is Dictionary or not tactical.get("trial_granted") is bool: return false
	for key in ["rotate","undo"]:
		if not _number(tactical.get(key)) or int(tactical[key])!=tactical[key]: return false
	var booster_metrics=value.get("booster_metrics",BoosterRules.metrics_defaults())
	if not booster_metrics is Dictionary: return false
	for kind in BoosterRules.TYPES:
		if not booster_metrics.get(kind) is Dictionary: return false
		for key in ["offers","clicks","shown","awarded","used"]:
			if not _number(booster_metrics[kind].get(key)): return false
	var purchases=value.get("purchase_metrics",{})
	if not purchases is Dictionary or purchases.size()>Catalog.PRODUCTS.size(): return false
	for id in purchases:
		if not Catalog.PRODUCTS.has(id) or not purchases[id] is Dictionary: return false
		for key in purchases[id]:
			if not key in ["views","opened","checkout","confirmed","cancelled","pending"] or not _number(purchases[id][key]): return false
	var boosts = value.get("boosts",{"hammer":1,"shuffle":2})
	if not boosts is Dictionary or boosts.size()!=2: return false
	for key in ["hammer","shuffle"]:
		if not _number(boosts.get(key)) or int(boosts[key])!=boosts[key]: return false
	if not value.get("neon_plus",false) is bool: return false
	if not value.get("tutorial_done",false) is bool: return false
	var billing_receipts = value.get("billing_receipts",[])
	if not billing_receipts is Array or billing_receipts.size()>10000: return false
	for receipt in billing_receipts:
		if not valid_billing_receipt(receipt): return false
	var receipts = value.get("boost_receipts",[])
	if not receipts is Array or receipts.size()>128: return false
	for receipt in receipts:
		if not receipt is String or receipt.is_empty() or receipt.length()>128: return false
	var charges = value.get("lab_charges",0)
	if not _number(charges) or int(charges) != charges or charges > 3: return false
	var bonus = value.get("result_bonus",{})
	if not bonus is Dictionary: return false
	if not bonus.is_empty():
		if not bonus.get("id") is String or bonus.id.is_empty(): return false
		if not _number(bonus.get("amount")) or bonus.amount < 1 or int(bonus.amount) != bonus.amount: return false
		if not bonus.get("claimed") is bool: return false
	var campaign = value.get("campaign",{"next":1,"completed":[],"session":{}})
	if not campaign is Dictionary or not _number(campaign.get("next")) or int(campaign.next)!=campaign.next or campaign.next<1 or campaign.next>Campaign.levels().size(): return false
	if not campaign.get("completed") is Array or campaign.completed.size()>Campaign.levels().size(): return false
	for id in campaign.completed:
		if not _number(id) or int(id)!=id or Campaign.definition(int(id)).is_empty(): return false
	var stars = campaign.get("stars",{})
	if not stars is Dictionary or stars.size()>Campaign.levels().size(): return false
	for id in stars:
		if not id is String or not id.is_valid_int() or not campaign.completed.any(func(done): return int(done)==int(id)): return false
		if not _number(stars[id]) or int(stars[id])!=stars[id] or stars[id]<1 or stars[id]>3: return false
	var restart_receipts = campaign.get("hammer_restart_receipts",[])
	if not restart_receipts is Array or restart_receipts.size()>128: return false
	for receipt in restart_receipts:
		if not receipt is String or receipt.length()!=32 or not receipt.is_valid_hex_number(): return false
	if not campaign.get("session") is Dictionary: return false
	if not campaign.session.is_empty():
		var saved = Board.restore(campaign.session)
		if saved==null or saved.mode!="campaign": return false
	var tester = value.get("tester",{"levels":{},"rescue":{"offers":0,"clicks":0,"shown":0,"awarded":0}})
	if not tester is Dictionary or not tester.get("levels") is Dictionary or tester.levels.size()>100: return false
	for key in tester.levels:
		var entry = tester.levels[key]
		if not key is String or not entry is Dictionary or not _number(entry.get("starts")) or not _number(entry.get("wins")): return false
	if not tester.get("rescue") is Dictionary: return false
	for key in ["offers","clicks","shown","awarded"]:
		if not _number(tester.rescue.get(key)): return false
	if not _number(tester.rescue.get("available_offers",0)): return false
	var hammer_metrics = tester.get("hammer_restart",{"offers":0,"clicks":0,"shown":0,"awarded":0})
	if not hammer_metrics is Dictionary: return false
	for key in ["offers","clicks","shown","awarded"]:
		if not _number(hammer_metrics.get(key)): return false
	if not AdPolicy.valid(value.get("monetization",AdPolicy.defaults())): return false
	if not value.session.is_empty() and Board.restore(value.session) == null: return false
	return true

func _number(v: Variant) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and v >= 0 and v <= 1000000000

func load_data() -> void:
	data = defaults()
	for file in [PATH, PATH+".bak"]:
		if not FileAccess.file_exists(file): continue
		var parsed = read_json(file)
		if validate(parsed):
			data = defaults()
			data.merge(parsed,true)
			data.campaign.get_or_add("stars",{})
			# Older policies could leave a misleading time/level skip in diagnostics.
			var previous_skip: String=str(data.monetization.get("last_skip",""))
			if not data.monetization.has("crystal_limits") and (previous_skip.contains("za mało czasu") or previous_skip.contains("not enough active time") or previous_skip.contains("poziomy 1–3")):
				data.monetization.erase("last_skip")
			data.monetization.crystal_limits = true
			if not parsed.has("tutorial_done"): data.tutorial_done = int(data.stats.moves)>0
			unlock_daily_theme()
			var next := Campaign.next_level(data.campaign.completed)
			if data.campaign.next!=next: data.campaign.next=next
			return

func save() -> bool:
	var file := FileAccess.open(PATH+".tmp",FileAccess.WRITE)
	if file == null:
		save_ok = false
		return false
	file.store_string(JSON.stringify(data))
	file.flush()
	file.close()
	var temp = read_json(PATH+".tmp")
	if not validate(temp):
		save_ok = false
		return false
	# Preserve the last valid backup even when recovering a corrupt primary.
	if FileAccess.file_exists(PATH):
		var old = read_json(PATH)
		if validate(old):
			if DirAccess.copy_absolute(PATH,PATH+".bak") != OK:
				save_ok = false
				return false
	save_ok = DirAccess.rename_absolute(PATH+".tmp",PATH) == OK
	return save_ok

func today() -> String:
	return Time.get_date_string_from_system()

func login_reward() -> int:
	var date := today()
	var last: String = data.login
	if not last.is_empty() and date<=last: return 0
	var before := data.duplicate(true)
	var progress: Dictionary = data.crystal_progress
	var successive := last.length()==10 and Progress.day_index(date)==Progress.day_index(last)+1
	progress.streak = int(progress.streak)+1 if successive else 1
	progress.best_streak = maxi(int(progress.best_streak),int(progress.streak))
	data.login = date
	data.coins += 15
	if save(): return 15
	data = before
	return 0

func update_week() -> void:
	var progress: Dictionary = data.crystal_progress
	var week := Progress.week_index(today())
	if week>int(progress.week):
		progress.week = week
		progress.week_runs = 0
		progress.week_claimed = false

func reward_ready(id: String) -> bool:
	var progress: Dictionary = data.crystal_progress
	match id:
		"weekly": return int(progress.week_runs)>=Progress.WEEK_TARGET and not progress.week_claimed
		"chapter": return data.campaign.completed.any(func(id): return int(id)==10) and not progress.chapter_claimed
		"streak": return int(progress.best_streak)>=7 and not progress.streak_claimed
		"season": return today().left(7)>str(progress.get("season_claimed","")) and season_stamps()>=Progress.SEASON_TARGET
	return false

func claim_progress_reward(id: String) -> bool:
	update_week()
	if not reward_ready(id): return false
	var before := data.duplicate(true)
	if id=="season":
		data.crystal_progress.season_claimed = today().left(7)
	else:
		data.crystal_progress["week_claimed" if id=="weekly" else id+"_claimed"] = true
	data.coins += Progress.REWARDS[id]
	if save(): return true
	data = before
	return false

func season_stamps() -> int:
	var prefix := today().left(7)+"-"
	var count := 0
	for date in data.daily:
		if date.begins_with(prefix) and date<=today() and data.daily[date]: count += 1
	return count

func rewarded_chest_available(date: String) -> bool:
	return date==today() and date>str(data.crystal_progress.get("ad_chest_day",""))

func claim_rewarded_chest(date: String) -> bool:
	if date>today() or date<=str(data.crystal_progress.get("ad_chest_day","")): return false
	var before := data.duplicate(true)
	data.crystal_progress.ad_chest_day = date
	data.coins += 25
	if save(): return true
	data = before
	return false

func player_level() -> int:
	return 1 + floori(sqrt(float(data.stats.games)*.5+float(data.campaign.completed.size())))

func daily_reward(date: String) -> int:
	if data.daily.get(date,false): return 0
	data.daily[date] = true
	data.monetization.daily_double[date] = {"amount":80,"claimed":false,"offered":false}
	unlock_daily_theme()
	data.coins += 80
	return 80

func purchase(id: String, price: int, effect := false) -> bool:
	var catalog := {"spark":0,"orbit":90,"nova":-1} if effect else {"neon":0,"aurora":120,"sunset":180,"plasma":240,"cyber_galaxy":-1,"ion":-1,"tidal":-1}
	if not catalog.has(id) or int(catalog[id]) != price: return false
	var before := data.duplicate(true)
	var key := "effects" if effect else "themes"
	var active := "effect" if effect else "theme"
	if id in data[key]:
		data[active] = id
		if save(): return true
		data = before
		return false
	if price<0: return false
	if data.coins < price: return false
	data.coins -= price
	data[key].append(id)
	data[active] = id
	if save(): return true
	data = before
	return false

func valid_billing_receipt(receipt: Variant) -> bool:
	if not receipt is String or receipt.length()!=64: return false
	for character in receipt:
		if not character in "0123456789abcdef": return false
	return true

func apply_verified_purchase(product: String, receipt: String) -> bool:
	var offer: Dictionary = Catalog.PRODUCTS.get(product,{})
	if offer.is_empty() or not valid_billing_receipt(receipt): return false
	var duplicate: bool = receipt in data.billing_receipts
	if duplicate and not offer.get("permanent",false): return true
	if not duplicate and data.billing_receipts.size()>=10000: return false

	var before := data.duplicate(true)
	if product==Catalog.PLUS:
		data.neon_plus = true
		data.ad_free = true
	for theme in offer.get("themes",[]):
		if not theme in data.themes: data.themes.append(theme)
	for effect in offer.get("effects",[]):
		if not effect in data.effects: data.effects.append(effect)
	for group in ["boosts","tactical"]:
		for item in offer.get(group,{}):
			data[group][item] += offer[group][item]
	data.crystals += int(offer.get("crystals",0))
	if not duplicate:
		data.billing_receipts.append(receipt)
		purchase_metric(product,"confirmed")
	if save(): return true
	data = before
	return false

func select_crystal_theme(id: String) -> bool:
	var offer: Dictionary = Catalog.PREMIUM_THEMES.get(id,{})
	if offer.is_empty(): return false
	var before := data.duplicate(true)
	if not id in data.themes:
		var price := int(offer.price)
		if price<=0 or int(data.crystals)<price: return false
		data.crystals -= price
		data.themes.append(id)
	data.theme = id
	if save(): return true
	data = before
	return false

func reconcile_cosmetic_purchases(owned: Array) -> void:
	var before := data.duplicate(true)
	for product in [Catalog.STARTER,Catalog.SEASONAL]:
		if product in owned: continue
		for theme in Catalog.PRODUCTS[product].themes:
			data.themes.erase(theme)
			if data.theme==theme: data.theme = "neon"
	if data!=before and not save(): data=before

func revoke_neon_plus() -> bool:
	if not data.neon_plus: return true
	var before := data.duplicate(true)
	data.neon_plus = false
	data.ad_free = false
	data.themes.erase("cyber_galaxy")
	data.effects.erase("nova")
	if data.theme=="cyber_galaxy": data.theme="neon"
	if data.effect=="nova": data.effect="spark"
	if save(): return true
	data = before
	return false

func read_json(path: String) -> Variant:
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) != OK: return null
	return parser.data

func add_plasma_charge() -> bool:
	if "plasma" in data.themes: return false
	var before := data.duplicate(true)
	data.lab_charges = mini(3,int(data.lab_charges)+1)
	if data.lab_charges == 3:
		data.themes.append("plasma")
		data.theme = "plasma"
	if save(): return true
	data = before
	return false

func prepare_result_bonus(amount: int) -> void:
	data.result_bonus = {} if amount <= 0 else {"id":Crypto.new().generate_random_bytes(16).hex_encode(),"amount":amount,"claimed":false}

func claim_result_bonus(id: String) -> bool:
	var bonus: Dictionary = data.result_bonus
	if bonus.is_empty() or bonus.id != id or bonus.claimed: return false
	var before := data.duplicate(true)
	data.coins += int(bonus.amount)
	bonus.claimed = true
	if save(): return true
	data = before
	return false

func set_age_band(band: String) -> bool:
	if not band in ["unknown","under_13","13_15","16_17","18_plus"]: return false
	data.age_band = band
	data.age_choice_made = true
	return save()

func can_add_rescue_pack() -> bool:
	return int(data.boosts.hammer)<999 and int(data.boosts.shuffle)<=997

func grant_rescue_pack(receipt: String) -> bool:
	if receipt.is_empty() or receipt.length()>128 or receipt in data.boost_receipts or not can_add_rescue_pack(): return false
	var before := data.duplicate(true)
	data.boosts.hammer += 1
	data.boosts.shuffle += 2
	data.boost_receipts.append(receipt)
	while data.boost_receipts.size()>128: data.boost_receipts.pop_front()
	if save(): return true
	data = before
	return false

func buy_rescue_pack() -> bool:
	if data.coins<90 or not can_add_rescue_pack(): return false
	var before := data.duplicate(true)
	data.coins -= 90
	data.boosts.hammer += 1
	data.boosts.shuffle += 2
	if save(): return true
	data = before
	return false

func spend_boost(id: String, session: Dictionary) -> bool:
	if not id in ["hammer","shuffle"] or int(data.boosts.get(id,0))<1: return false
	var board = Board.restore(session)
	if board==null or board.mode in ["daily","campaign"] or board.ended: return false
	var before := data.duplicate(true)
	data.boosts[id] -= 1
	data.session = session
	if save(): return true
	data = before
	return false

func daily_stamps() -> int:
	var count := 0
	for date in data.daily:
		if data.daily[date] and date.length()==10 and Time.get_date_string_from_unix_time(int(Time.get_unix_time_from_datetime_string(date+"T00:00:00")))==date: count += 1
	return count

func unlock_daily_theme() -> void:
	if daily_stamps()>=5 and not "tidal" in data.themes: data.themes.append("tidal")

func count_level(id: int, key: String) -> void:
	var index := str(id)
	if not data.tester.levels.has(index): data.tester.levels[index] = {"starts":0,"wins":0}
	data.tester.levels[index][key] = mini(1000000000,int(data.tester.levels[index][key])+1)

func count_rescue(key: String) -> void:
	data.tester.rescue[key] = mini(1000000000,int(data.tester.rescue.get(key,0))+1)

func complete_campaign(board) -> bool:
	if board.mode!="campaign" or board.ended or not Campaign.won(board): return false
	var before := data.duplicate(true)
	var id := int(board.campaign.level)
	board.ended = true
	count_level(id,"wins")
	if not board.completion_recorded: record_completed_run("campaign:"+str(board.campaign.attempt))
	board.completion_recorded=true
	data.stats.games += 1
	if not data.campaign.completed.any(func(done): return int(done)==id):
		data.campaign.completed.append(id)
		data.coins += 20
	var ratings: Dictionary = data.campaign.get_or_add("stars",{})
	ratings[str(id)] = maxi(int(ratings.get(str(id),0)),Campaign.star_rating(board))
	data.campaign.next = Campaign.next_level(data.campaign.completed)
	var reward: String = Campaign.definition(id).get("reward_theme","")
	if not reward.is_empty() and not reward in data.themes: data.themes.append(reward)
	data.campaign.session = board.snapshot()
	if save(): return true
	data = before
	board.ended = false
	board.completion_recorded=false
	return false

func claim_campaign_rescue(attempt: String) -> bool:
	var saved: Dictionary = data.campaign.session
	var board = Board.restore(saved)
	if board==null or board.mode!="campaign" or board.campaign.attempt!=attempt or board.campaign.rescue_used: return false
	var before := data.duplicate(true)
	if not Campaign.apply_rescue(board): return false
	data.campaign.session = board.snapshot()
	count_rescue("awarded")
	if save(): return true
	data = before
	return false

func tester_details() -> String:
	var lines: PackedStringArray = ["Neon Block Master / "+str(ProjectSettings.get_setting("application/config/version")),"Scope: LOCAL DEVICE, since campaign update; no server analytics.","Package: "+("preview (separate test save)" if OS.has_feature("ads_test") else "main application save")]
	for level in Campaign.levels():
		var entry: Dictionary = data.tester.levels.get(str(int(level.id)),{"starts":0,"wins":0})
		lines.append("Level %d: starts=%d, completed=%d" % [int(level.id),int(entry.starts),int(entry.wins)])
	lines.append("Rescue: offers=%d, clicks=%d, SDK shown=%d, saved earned rewards=%d" % [int(data.tester.rescue.offers),int(data.tester.rescue.clicks),int(data.tester.rescue.shown),int(data.tester.rescue.awarded)])
	lines.append("Continuation ready offers=%d (screen offers above also include unavailable ads)" % int(data.tester.rescue.get("available_offers",0)))
	var hammer: Dictionary = data.tester.get("hammer_restart",{"offers":0,"clicks":0,"shown":0,"awarded":0})
	lines.append("Hammer restart: ready offers=%d, clicks=%d, SDK shown=%d, rewarded new attempts=%d" % [int(hammer.offers),int(hammer.clicks),int(hammer.shown),int(hammer.awarded)])
	lines.append(monetization_details())
	lines.append("Booster opportunities / LOCAL: "+JSON.stringify(data.booster_metrics))
	lines.append("Play offers vs verified transactions / LOCAL: "+JSON.stringify(data.purchase_metrics))
	lines.append("Daily: %d different completed dates (local clock)" % daily_stamps())
	return "\n".join(lines)

func count_hammer_restart(key: String) -> void:
	if not data.tester.has("hammer_restart"): data.tester.hammer_restart = {"offers":0,"clicks":0,"shown":0,"awarded":0}
	data.tester.hammer_restart[key] = mini(1000000000,int(data.tester.hammer_restart[key])+1)

func claim_campaign_hammer_restart(source_attempt: String) -> bool:
	var board = Board.restore(data.campaign.session)
	if board==null or board.mode!="campaign" or board.campaign.attempt!=source_attempt or board.ended or not board.campaign.failed or not board.campaign.rescue_used: return false
	var receipts: Array = data.campaign.get("hammer_restart_receipts",[])
	if source_attempt in receipts: return false
	var before := data.duplicate(true)
	var prior_count: int=int(data.monetization.completed)
	record_completed_run("campaign:"+source_attempt)
	data.monetization.completed=prior_count
	var fresh := Board.new()
	Campaign.begin(fresh,int(board.campaign.level))
	fresh.campaign.bonus_hammer = 1
	receipts = receipts.duplicate()
	receipts.append(source_attempt)
	while receipts.size()>128: receipts.pop_front()
	data.campaign.hammer_restart_receipts = receipts
	data.campaign.session = fresh.snapshot()
	count_level(int(fresh.campaign.level),"starts")
	count_hammer_restart("awarded")
	if save(): return true
	data = before
	return false

func use_campaign_hammer(attempt: String, at: Vector2i) -> Array:
	var board = Board.restore(data.campaign.session)
	if board==null or board.mode!="campaign" or board.campaign.attempt!=attempt: return []
	var before := data.duplicate(true)
	var cleared: Array = board.hammer(at)
	if cleared.is_empty(): return []
	data.campaign.session = board.snapshot()
	if save(): return cleared
	data = before
	return []

func policy_day() -> void:
	var state: Dictionary = data.monetization
	# Backwards clock changes do not reopen a daily budget.
	if state.day.is_empty() or today()>state.day:
		state.day=today();state.daily_automatic=0;state.reservations=[]

func record_completed_run(key: String) -> void:
	var state: Dictionary = data.monetization
	if key.is_empty() or key in state.completed_ids: return
	state.completed_ids.append(key)
	while state.completed_ids.size()>256: state.completed_ids.pop_front()
	state.completed=mini(1000000000,int(state.completed)+1)
	update_week()
	data.crystal_progress.week_runs = mini(Progress.WEEK_TARGET,int(data.crystal_progress.week_runs)+1)

func metric(kind: String) -> void:
	var values: Dictionary = data.monetization.metrics
	if not values.has(kind) and kind!="chest": kind="other"
	values[kind]=mini(1000000000,int(values.get(kind,0))+1)

func reset_fullscreen_gate() -> void:
	data.monetization.active_seconds=0.0
	data.monetization.completed=0
	# Keep the durable dedup ledger across fullscreen resets (same attempt != new run).

func reserve_automatic(id: String) -> bool:
	policy_day()
	var before:=data.duplicate(true)
	data.monetization.reservations.append(id)
	if save(): return true
	data=before
	return false

func release_automatic(id: String) -> void:
	data.monetization.reservations.erase(id)
	save()

func automatic_presented(id: String, context: Dictionary) -> bool:
	var state: Dictionary = data.monetization
	if not id in state.reservations: return false
	policy_day()
	state.reservations.erase(id)
	state.daily_automatic+=1
	reset_fullscreen_gate()
	metric("automatic")
	if not state.followup.is_empty(): metric("left_without_move")
	state.followup={"id":id,"run":"","mode":str(context.get("next_mode","campaign")),"level":int(context.get("next_level",0))}
	save()
	return true

func bind_followup(run: String, mode: String, level: int) -> void:
	var follow: Dictionary = data.monetization.followup
	if follow.is_empty(): return
	if follow.run==run: return
	if follow.run.is_empty() and follow.mode==mode and int(follow.level)==level:
		follow.run=run
	else:
		metric("left_without_move")
		data.monetization.followup={}

func first_move(run: String) -> void:
	var follow: Dictionary = data.monetization.followup
	if not follow.is_empty() and follow.run==run:
		metric("first_moves")
		data.monetization.followup={}

func daily_double_offer(day: String) -> Dictionary:
	if day!=today() or not data.daily.get(day,false): return {}
	return data.monetization.daily_double.get(day,{})

func begin_daily_double(day: String) -> String:
	var entry:=daily_double_offer(day)
	if entry.is_empty() or entry.claimed: return ""
	var before:=data.duplicate(true)
	var token:=Crypto.new().generate_random_bytes(16).hex_encode()
	entry.request=token
	metric("daily_double_clicks")
	if save(): return token
	data=before
	return ""

func claim_daily_double(day: String, token := "") -> bool:
	var entry: Dictionary = data.monetization.daily_double.get(day,{})
	if entry.is_empty() or not data.daily.get(day,false) or entry.claimed or token.is_empty() or entry.get("request","")!=token: return false
	var before:=data.duplicate(true)
	data.coins+=int(entry.amount)
	entry.claimed=true
	metric("daily_double_awards")
	if save(): return true
	data=before
	return false

func recover_campaign_hammer(attempt: String, at: Vector2i, from_stock: bool) -> Array:
	var board=Board.restore(data.campaign.session)
	if board==null or board.mode!="campaign" or board.campaign.attempt!=attempt or not board.campaign.failed or board.ended: return []
	if from_stock and data.boosts.hammer<1: return []
	var bonus:=int(board.campaign.get("bonus_hammer",0))
	if not from_stock and bonus<1: return []
	var before:=data.duplicate(true)
	board.campaign.failed=false
	board.campaign.bonus_hammer=1
	var cleared: Array = board.hammer(at)
	if cleared.is_empty(): return []
	if from_stock:
		board.campaign.bonus_hammer=bonus
		data.boosts.hammer-=1
	board.campaign.limit=maxi(int(board.campaign.limit),board.moves+1)
	board.campaign.hammer_hint_seen=true
	if not board.has_moves():
		var plan:=Campaign.rescue_plan(board)
		board.hand=[{"shape":plan.shape.duplicate(true),"color":4},{"shape":[[0,0]],"color":1},{"shape":[[0,0],[1,0]],"color":2}]
	data.campaign.session=board.snapshot()
	if save(): return cleared
	data=before
	return []

func monetization_details() -> String:
	var state: Dictionary = data.monetization
	var values: Dictionary = state.metrics
	var claims:=0
	for entry in state.daily_double.values():
		if entry.claimed: claims+=1
	return "LOCAL monetization (since 2.0.2, this save only, no game-wide analytics):\nSDK shows: automatic=%d, rescue=%d, hammer restart=%d, Daily double=%d, pack=%d, other=%d\nAfter automatic: first move=%d, left without move=%d, unresolved=%d\nGate: Próg czasu wyłączony / Time threshold disabled, %d completed; day %s: shown=%d, reserved/uncertain=%d\nDaily doubles claimed=%d; ready offers=%d, clicks=%d" % [int(values.automatic),int(values.rescue),int(values.hammer_restart),int(values.daily_double),int(values.pack),int(values.other),int(values.first_moves),int(values.left_without_move),0 if state.followup.is_empty() else 1,int(state.completed),state.day,int(state.daily_automatic),state.reservations.size(),claims,int(values.daily_double_offers),int(values.daily_double_clicks)]


func booster_count(kind: String, board=null) -> int:
	if kind in ["rotate","undo"]: return int(data.tactical.get(kind,0))
	var count:=int(data.boosts.get(kind,0))
	if kind=="hammer" and board!=null and board.mode=="campaign": count+=int(board.campaign.get("bonus_hammer",0))
	return count

func board_key(board) -> String:
	return "campaign:"+str(board.campaign.attempt) if board.mode=="campaign" else str(board.run_id)

func saved_board(key: String):
	var board=Board.restore(data.campaign.session if key.begins_with("campaign:") else data.session)
	return board if board!=null and board_key(board)==key else null

func save_board(board) -> void:
	if board.mode=="campaign": data.campaign.session=board.snapshot()
	else: data.session=board.snapshot()

func booster_metric(kind: String, event: String) -> void:
	if kind in BoosterRules.TYPES and data.booster_metrics[kind].has(event): data.booster_metrics[kind][event]=mini(1000000000,int(data.booster_metrics[kind][event])+1)

func purchase_metric(id: String, event: String) -> void:
	if not data.purchase_metrics.has(id): data.purchase_metrics[id]={}
	data.purchase_metrics[id][event]=mini(1000000000,int(data.purchase_metrics[id].get(event,0))+1)

func apply_tactical(key: String, kind: String, slot := -1) -> bool:
	var board=saved_board(key)
	if not kind in ["rotate","undo"] or board==null or booster_count(kind)<1 or not BoosterRules.useful(board,kind): return false
	var before:=data.duplicate(true)
	var score:int=board.score;var moves:int=board.moves;var lines:int=board.lines
	if not (board.rotate_piece(slot) if kind=="rotate" else board.undo_move()): return false
	data.tactical[kind]-=1
	if kind=="undo":
		data.stats.moves=maxi(0,int(data.stats.moves)-(moves-board.moves))
		data.stats.lines=maxi(0,int(data.stats.lines)-(lines-board.lines))
		data.stats.points=maxi(0,int(data.stats.points)-(score-board.score))
	booster_metric(kind,"used")
	save_board(board)
	if save(): return true
	data=before
	return false

func note_refill_offer(key: String, kind: String) -> void:
	var board=saved_board(key)
	if board==null or not BoosterRules.useful(board,kind) or booster_count(kind,board)>0 or board.refill_receipts.size()>=int(BoosterRules.LIMITS.reward_refills_per_run): return
	var id:=kind+":"+str(board.refill_receipts.size())
	if id in board.refill_offers: return
	board.refill_offers.append(id);booster_metric(kind,"offers");save_board(board);save()

func begin_refill(key: String, kind: String) -> String:
	var board=saved_board(key)
	if board==null or not BoosterRules.useful(board,kind) or booster_count(kind,board)>0 or board.refill_receipts.size()>=int(BoosterRules.LIMITS.reward_refills_per_run): return ""
	var before:=data.duplicate(true)
	var id:=Crypto.new().generate_random_bytes(16).hex_encode()
	board.refill_request={"id":id,"kind":kind};booster_metric(kind,"clicks");save_board(board)
	if save(): return id
	data=before
	return ""

func claim_refill(key: String, kind: String, receipt: String) -> bool:
	var board=saved_board(key)
	if board==null or board.ended or board.completion_recorded or board.refill_request.get("id","")!=receipt or board.refill_request.get("kind","")!=kind or receipt in board.refill_receipts or board.refill_receipts.size()>=int(BoosterRules.LIMITS.reward_refills_per_run): return false
	var before:=data.duplicate(true)
	if kind in ["rotate","undo"]: data.tactical[kind]+=1
	else: data.boosts[kind]+=1
	board.refill_receipts.append(receipt);board.refill_request={}
	booster_metric(kind,"awarded");save_board(board)
	if save(): return true
	data=before
	return false

func use_owned_campaign_hammer(attempt: String, at: Vector2i) -> Array:
	var board=saved_board("campaign:"+attempt)
	if board==null or board.campaign.failed or data.boosts.hammer<1: return []
	var before:=data.duplicate(true)
	var bonus:int=int(board.campaign.get("bonus_hammer",0))
	board.campaign.bonus_hammer=1
	var cleared: Array=board.hammer(at)
	if cleared.is_empty(): return []
	board.campaign.bonus_hammer=bonus;data.boosts.hammer-=1;save_board(board)
	if save(): return cleared
	data=before
	return []
