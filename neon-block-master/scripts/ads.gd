extends Node
const Policy = preload("res://scripts/ad_policy.gd")
## SDK adapter is loaded only on Android with the actual native singletons.
## No simulated impressions or rewards. Entitlement can later be set by verified Billing.
signal reward_presented
signal availability_changed
signal fullscreen_changed(active: bool)
var adapter: Node
var dragging := false
var fullscreen := false
var last_reward := -10000
var was_available := false
var start_after := 0.0
var startup_error := ""
var previous_reward_time := -10000.0
var session_automatic := 0
var last_automatic_skip: String:
	get: return str(Store.data.monetization.get("last_skip","Jeszcze nie sprawdzano przejścia / no result transition yet"))
	set(value): Store.data.monetization["last_skip"]=value.left(16384)
var automatic_show_seen := false
var automatic_id := ""
var automatic_context: Dictionary = {}
var active_reward_kind := "other"
var reward_show_recorded := true
var automatic_limits := Policy.LIMITS.duplicate()

func _ready() -> void:
	automatic_limits = Policy.configured(AppConfig.features.get("automatic_limits"))
	reward_presented.connect(_reward_was_presented)
	# Let the first game frame and Android activity startup complete first.
	start_after = Time.get_ticks_msec()/1000.0+1.5

func start_if_allowed() -> void:
	if adapter != null: return
	if not AppConfig.ads_allowed() or (not AppConfig.feature("automatic_ads") and not AppConfig.feature("rewarded_ads")):
		startup_error = "Ads disabled by app configuration"
		return
	if OS.get_name() != "Android": return
	if not Engine.has_singleton("PoingGodotAdMob"):
		startup_error = "Missing Android plugin: PoingGodotAdMob"
		return
	var sdk = load("res://scripts/admob_adapter.gd")
	if sdk == null: return
	adapter = sdk.new()
	add_child(adapter)
	adapter.changed.connect(func(): availability_changed.emit())
	adapter.reward_presented.connect(func(): reward_presented.emit())
	adapter.interstitial_presented.connect(_automatic_was_presented)
	adapter.reward_failed.connect(func():
		last_reward = previous_reward_time
		availability_changed.emit())
	adapter.visibility.connect(func(active):
		fullscreen = active
		fullscreen_changed.emit(active))
	adapter.initialize()
	availability_changed.emit()

func retry() -> void:
	if adapter == null: start_if_allowed()
	elif not fullscreen: adapter.retry()

func status_text() -> String:
	var pl: bool = Store.data.settings.language=="pl"
	if not AppConfig.feature("rewarded_ads"): return "Reklamy z nagrodą są wyłączone." if pl else "Rewarded ads are disabled."
	if OS.get_name()!="Android": return "Reklamy są dostępne na Androidzie." if pl else "Ads are available on Android."
	return device_status(pl)

func device_status(pl: bool) -> String:
	if adapter==null:
		if not startup_error.is_empty(): return "Moduł reklam jest niedostępny w tej wersji." if pl else "The ad module is unavailable in this build."
		return "Uruchamianie modułu reklam…" if pl else "Starting the ad module…"
	if fullscreen: return "Reklama jest wyświetlana." if pl else "Ad is being shown."
	if adapter.rewarded!=null:
		var wait := maxi(0,ceili(Policy.REWARDED_COOLDOWN-(Time.get_ticks_msec()/1000.0-last_reward)))
		if wait>0: return ("Kolejna reklama z nagrodą za %d s." if pl else "Next rewarded ad in %d s.") % wait
		return "Reklama gotowa — pakiet czeka na odbiór." if pl else "Ad ready — claim your rescue pack."
	if adapter.webview_busy: return "Przygotowywanie WebView…" if pl else "Preparing WebView…"
	if adapter.consent_busy: return "Sprawdzanie ustawień reklam…" if pl else "Checking ad settings…"
	if adapter.initializing: return "Inicjalizacja Google Ads…" if pl else "Initializing Google Ads…"
	if adapter.reward_loading: return "Pobieranie reklamy…" if pl else "Loading an ad…"
	if not adapter.last_error.is_empty():
		if adapter.last_error.to_lower().contains("javascriptengine"):
			return "Nie udało się załadować silnika reklamy. Otwórz Status reklam." if pl else "The ad engine could not load. Open Ad status."
		if adapter.last_error.begins_with("WebView"):
			return "WebView nie wykonał testu JavaScript. Szczegóły w Statusie reklam." if pl else "WebView did not complete the JavaScript test. See Ad status."
		if adapter.reward_error_domain=="com.google.android.gms.ads":
			if adapter.reward_error_code==3: return "Google nie ma teraz dostępnej reklamy. Spróbuj później." if pl else "Google has no ad available right now. Try later."
			if adapter.reward_error_code==2: return "Nie udało się połączyć z reklamą. Sprawdź internet i ponów." if pl else "Could not connect to the ad service. Check your connection and retry."
			if adapter.reward_error_code==1: return "Reklamy wymagają sprawdzenia konfiguracji." if pl else "The ad configuration needs checking."
		return "Reklama niedostępna. Szczegóły w Statusie reklam." if pl else "Ad unavailable. See Ad status for details."
	return "Reklama niedostępna. Dotknij „Ponów”." if pl else "Ad unavailable. Tap Retry."

func details_text() -> String:
	var result := "Neon Block Master / "+str(ProjectSettings.get_setting("application/config/version","unknown"))+"\n"
	result += "Google Mobile Ads / production units\n" if AppConfig.production() else "Google Mobile Ads / test units\n"
	result += automatic_status_text()+"\n\nRewarded / z nagrodą: "+status_text()+"\n"
	result += "Automatic policy: session=%d/%d, Plus=%s, limits=%s\n" % [session_automatic,int(automatic_limits.per_session),Store.data.neon_plus or Store.data.ad_free,JSON.stringify(automatic_limits)]
	result += "Play ownership resolved: %s\n" % Billing.ownership_known
	if adapter==null:
		return result+"Native SDK: "+str(Engine.has_singleton("PoingGodotAdMob"))+"\nWebView bridge: "+str(Engine.has_singleton("NeonWebView"))+"\nUMP bridge: "+str(Engine.has_singleton("NeonConsent"))+"\n"+startup_error
	result += "Stage: "+adapter.stage+"\n"
	if not adapter.webview_info.is_empty():
		result += "\nWebView: "+str(adapter.webview_info.get("provider","unknown"))
		result += "\nJavaScript: "+str(adapter.webview_info.get("ok",false))
		result += "\n"+str(adapter.webview_info.get("message",""))+"\n\n"
	if not adapter.last_error.is_empty(): result += adapter.last_error+"\n\n"
	if not adapter.interstitial_error.is_empty(): result += "Interstitial:\n"+adapter.interstitial_error+"\n\n"
	result += "State: WebView=%s, consent_busy=%s, consent_ready=%s, initialized=%s\n\n" % [adapter.webview_ready,adapter.consent_busy,adapter.consent_ready,adapter.initialized]
	result += "\n".join(adapter.events)
	if not adapter.webview_logs.is_empty(): result += "\n\nSDK log (this app only):\n"+adapter.webview_logs
	return result

func reward_available() -> bool:
	return AppConfig.feature("rewarded_ads") and AppConfig.ads_allowed() and adapter != null and adapter.rewarded != null and not dragging and not fullscreen and Time.get_ticks_msec()/1000-last_reward >= Policy.REWARDED_COOLDOWN

func reward_is_loading() -> bool:
	if adapter!=null and adapter.rewarded!=null: return false
	return adapter!=null and (adapter.webview_busy or adapter.consent_busy or adapter.initializing or adapter.reward_loading)

func reward_cooldown_seconds() -> int:
	return maxi(0,ceili(Policy.REWARDED_COOLDOWN-(Time.get_ticks_msec()/1000.0-last_reward)))

func reward(callback: Callable, placement := "other") -> bool:
	if not reward_available(): return false
	active_reward_kind=placement if placement in ["rescue","hammer_restart","daily_double","pack","chest","result_double","plasma","booster_rotate","booster_undo","booster_hammer","booster_shuffle"] else "other"
	reward_show_recorded=false
	previous_reward_time = last_reward
	last_reward = Time.get_ticks_msec()/1000
	var kind := active_reward_kind
	Analytics.record("rewarded_offer",{"placement":kind})
	adapter.show_reward(func():
		Analytics.record("rewarded_completed",{"placement":kind})
		if callback.is_valid(): callback.call())
	return true

func add_active_time(delta: float) -> void:
	if fullscreen or delta<=0 or not is_finite(delta): return
	Store.data.monetization.active_seconds=minf(1000000000,float(Store.data.monetization.active_seconds)+delta)

func _reward_was_presented() -> void:
	if reward_show_recorded: return
	reward_show_recorded=true
	Store.reset_fullscreen_gate()
	Store.metric(active_reward_kind)
	if active_reward_kind.begins_with("booster_"): Store.booster_metric(active_reward_kind.trim_prefix("booster_"),"shown")
	Store.save()

func automatic_reason(context: Dictionary) -> String:
	Store.policy_day()
	var policy_context:=context.duplicate()
	policy_context["tutorial_complete"]=Store.data.tutorial_done
	var reason:=Policy.skip_reason(Store.data.monetization,session_automatic,policy_context,Store.data.neon_plus or Store.data.ad_free,automatic_limits)
	if not reason.is_empty(): return reason
	if not AppConfig.feature("automatic_ads") or not AppConfig.ads_allowed(): return "reklamy wyłączone w konfiguracji / disabled"
	if not Billing.automatic_entitlement_ready(): return "oczekiwanie na przywrócenie Neon Plus / ownership unresolved"
	if dragging or fullscreen or not automatic_id.is_empty(): return "inne przejście lub reklama w toku / busy"
	return ""

func automatic_eligible(context: Dictionary) -> bool:
	return automatic_reason(context).is_empty()

func automatic_ready_text() -> String:
	if adapter==null: return "AdMob: brak modułu / SDK unavailable"
	if not adapter.consent_ready: return "AdMob: oczekiwanie na UMP / consent pending"
	if adapter.interstitial!=null: return "AdMob: gotowa / ready"
	if adapter.interstitial_loading: return "AdMob: ładowanie / loading"
	if not adapter.interstitial_error.is_empty(): return "AdMob: "+str(adapter.interstitial_error).left(220)
	return "AdMob: niedostępna / not ready"

func automatic_status_text() -> String:
	Store.policy_day()
	var state: Dictionary=Store.data.monetization
	var pl: bool=Store.data.settings.language=="pl"
	var title: String="Automatyczna" if pl else "Automatic"
	var progress: String=("Partie %d/%d · Próg czasu wyłączony" if pl else "Runs %d/%d · Time threshold disabled") % [int(state.completed),int(automatic_limits.completed_runs)]
	if float(automatic_limits.active_seconds)>0:
		progress = ("Partie %d/%d · Gra %d/%d s" if pl else "Runs %d/%d · Play %d/%d s") % [int(state.completed),int(automatic_limits.completed_runs),int(state.active_seconds),int(automatic_limits.active_seconds)]
	var caps: String= ("Sesja %d/%d · Dzień %d/%d" if pl else "Session %d/%d · Day %d/%d") % [session_automatic,int(automatic_limits.per_session),int(state.daily_automatic),int(automatic_limits.per_day)]
	if not state.reservations.is_empty(): caps+=(" · rezerwacje: %d" if pl else " · reservations: %d") % state.reservations.size()
	return "%s\n%s\n%s\n%s\n%s: %s" % [title,progress,caps,automatic_ready_text(),"Ostatnie pominięcie" if pl else "Last skip",last_automatic_skip.left(220)]

func transition(next: Callable, context: Dictionary) -> bool:
	var reason:=automatic_reason(context)
	if not reason.is_empty():
		last_automatic_skip=reason
		next.call()
		return false
	if adapter==null or adapter.interstitial==null or not adapter.consent_ready:
		last_automatic_skip=automatic_ready_text()
		Store.metric("skipped_not_ready")
		Store.save()
		next.call()
		return false
	var id:=Crypto.new().generate_random_bytes(16).hex_encode()
	if not Store.reserve_automatic(id):
		last_automatic_skip="nie zapisano rezerwacji / save failed"
		next.call()
		return false
	automatic_id=id
	automatic_show_seen=false
	automatic_context=context.duplicate(true)
	var done:=func():
		if automatic_id!=id: return
		if not automatic_show_seen:
			last_automatic_skip="błąd wyświetlenia / show failed: "+adapter.interstitial_error if not adapter.interstitial_error.is_empty() else "SDK nie potwierdziło wyświetlenia / show not confirmed"
		Store.release_automatic(id)
		automatic_id=""
		automatic_context={}
		if next.is_valid(): next.call()
	if not adapter.show_interstitial(done): done.call()
	return true

func _automatic_was_presented() -> void:
	if automatic_id.is_empty(): return
	if Store.automatic_presented(automatic_id,automatic_context):
		automatic_show_seen=true
		session_automatic+=1

func privacy_required() -> bool:
	return adapter != null and adapter.has_method("privacy_required") and adapter.privacy_required()

func privacy() -> void:
	if adapter != null: adapter.privacy()

func _process(_delta: float) -> void:
	if adapter==null and OS.get_name()=="Android" and Time.get_ticks_msec()/1000.0>=start_after:
		start_after = Time.get_ticks_msec()/1000.0+5
		start_if_allowed()
	if adapter == null: return
	var available := reward_available()
	if available != was_available:
		was_available = available
		availability_changed.emit()
