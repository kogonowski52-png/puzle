extends Control
const BoosterRules=preload("res://scripts/booster_rules.gd")
const Board = preload("res://scripts/board.gd")
const Campaign = preload("res://scripts/campaign.gd")
const View = preload("res://scripts/board_view.gd")
const Backdrop = preload("res://scripts/backdrop.gd")
const Crystal = preload("res://scripts/crystal_style.gd")
const Catalog = preload("res://scripts/product_catalog.gd")
const Progress = preload("res://scripts/crystal_progress.gd")
const WHITE := Color("eff3ff")
const MUTED := Color("a9b8d7")
const CYAN := Color("87eaff")
const PURPLE := Color("b79aff")
var stage: Control
var background: Control
var ui: Control
var overlay: Control
var view: Control
var model: PuzzleBoard
var screen := "splash"
var score_label: Label
var sub_label: Label
var notice: Label
var toast_time := 0.0
var save_clock := 0.0
var touch_id := -1
var result_reward := 0
var regular := preload("res://assets/regular.ttf")
var bold := preload("res://assets/bold.ttf")
var captures := false
var hammer_aim := false
var hammer_touch := false
var boost_return_game := false
var ad_state_label: Label
var ad_detail_label: Label
var ad_ui_clock := 0.0
var hammer_button: Button
var game_instruction: Label
var premium_status: Label
var rescue_ad_button: Button
var suppress_mouse_until := 0
var drag_has_motion := false
var campaign_reward_button: Button
var campaign_retry_button: Button
var campaign_ad_attempt := ""
var campaign_ad_shown := false
var campaign_ad_kind := "continuation"
var app_active := true
var transition_pending := false
var resume_transition_on_focus := false
var daily_double_button: Button
var failure_hammer_mode := false
var failure_hammer_from_stock := false
var tester_report_label: Label
var rotate_selecting := false
var booster_focus := "rotate"
var booster_offer: Button
var booster_status: Label
var premium_seen: Array=[]
var shop_from_reward := false
var privacy_button: Button
var premium_scroll: ScrollContainer
var ad_chest_button: Button

func t(pl: String, en: String) -> String:
	return pl if Store.data.settings.language == "pl" else en

func _ready() -> void:
	get_tree().auto_accept_quit = false
	Analytics.start_session()
	background = Backdrop.new()
	background.motion = not Store.data.settings.get("reduced_motion",false)
	add_child(background)
	stage = Control.new()
	add_child(stage)
	view = View.new()
	stage.add_child(view)
	ui = Control.new()
	stage.add_child(ui)
	overlay = Control.new()
	stage.add_child(overlay)
	notice = Label.new()
	notice.position = Vector2(44,1190)
	notice.size = Vector2(632,55)
	notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notice.clip_text = true
	notice.add_theme_font_override("font",bold)
	notice.add_theme_font_size_override("font_size",18)
	notice.add_theme_color_override("font_color",CYAN)
	stage.add_child(notice)
	get_viewport().size_changed.connect(resize_stage)
	resize_stage()
	Ads.availability_changed.connect(_ads_changed)
	Ads.reward_presented.connect(_campaign_ad_presented)
	Billing.changed.connect(_billing_changed)
	Billing.message.connect(_billing_message)
	Ads.fullscreen_changed.connect(func(active):
		Sound.set_ad_active(active)
		if not active and screen=="tactical": tactical_panel(booster_focus)
		if not active: campaign_ad_attempt = ""
		if active and screen == "game": pause_game()
		elif screen == "result": result_screen())
	artwork(ui, Rect2(0,125,720,1080))
	display_title("Neon Block Master", 46, Rect2(24,60,672,90))
	label(ui,"CRYSTAL EDITION",20,Vector2(40,148),Vector2(640,40),Crystal.GOLD,true)
	var tween := create_tween()
	ui.modulate.a = 0
	tween.tween_property(ui,"modulate:a",1.0,.25)
	tween.tween_interval(.1)
	tween.tween_callback(func():
		launch_menu())

func resize_stage() -> void:
	var area := get_viewport_rect().size
	background.size = area
	background.queue_redraw()
	var inset := Vector2.ZERO
	if OS.get_name() == "Android":
		var safe := DisplayServer.get_display_safe_area()
		var ratio := area/Vector2(DisplayServer.window_get_size())
		inset = Vector2(safe.position)*ratio
		area = Vector2(safe.size)*ratio
	var factor := minf(area.x/720.0,area.y/1280.0)
	stage.scale = Vector2.ONE*factor
	stage.position = inset+(area-Vector2(720,1280)*factor)/2

func style(bg: Color, border: Color, radius := 20) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(1)
	s.set_corner_radius_all(radius)
	s.content_margin_left = 24
	s.content_margin_right = 24
	return s

func label(parent: Node, text: String, font_size: int, pos: Vector2, dims: Vector2, color := WHITE, heavy := false, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new()
	l.clip_text = true
	l.text = text
	l.position = pos
	l.size = dims
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font",bold if heavy else regular)
	l.add_theme_font_size_override("font_size",font_size)
	l.add_theme_color_override("font_color",color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l

func button(parent: Node, text: String, rect: Rect2, action: Callable, primary := false, disabled := false) -> Button:
	var b := Button.new()
	b.text = text
	b.position = rect.position
	b.size = rect.size
	b.add_theme_font_override("font",bold)
	b.add_theme_font_size_override("font_size",22)
	b.add_theme_color_override("font_color",Crystal.GOLD if primary else WHITE)
	b.add_theme_color_override("font_disabled_color",MUTED)
	b.add_theme_color_override("font_hover_color",Color("fff0d3") if primary else CYAN)
	b.add_theme_color_override("font_pressed_color",WHITE)
	b.add_theme_stylebox_override("normal",Crystal.surface(Crystal.ACTION if primary else Crystal.CONTROL))
	b.add_theme_stylebox_override("hover",Crystal.surface(Crystal.ACTION_HOVER if primary else Crystal.CONTROL_HOVER))
	b.add_theme_stylebox_override("pressed",Crystal.surface(Crystal.ACTION_PRESSED if primary else Crystal.CONTROL_HOVER))
	b.add_theme_stylebox_override("disabled",Crystal.surface(Crystal.DISABLED))
	b.add_theme_stylebox_override("focus",style(Color(0,0,0,0),PURPLE))
	b.disabled = disabled
	b.pressed.connect(func():
		if Ads.fullscreen or transition_pending: return
		Sound.play("click")
		action.call())
	parent.add_child(b)
	return b

func panel(parent: Node, rect: Rect2) -> Panel:
	var p := Panel.new()
	p.position = rect.position
	p.size = rect.size
	p.add_theme_stylebox_override("panel",Crystal.surface(Crystal.CARD))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(p)
	return p

func clear_nodes(node: Node) -> void:
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()

func change(next: String) -> void:
	if next!="game": failure_hammer_mode=false
	screen = next
	cancel_drag()
	view.active = next == "game"
	view.queue_redraw()
	clear_nodes(ui)
	clear_nodes(overlay)
	notice.text = ""
	notice.position = Vector2(44,1190)
	notice.size = Vector2(632,55)
	hammer_aim = false
	hammer_touch = false
	view.hammer_preview = Vector2i(-1,-1)
	toast_time = 0.0
	if Store.data.settings.get("reduced_motion",false):
		ui.modulate.a = 1.0
	else:
		ui.modulate.a = 0.0
		create_tween().tween_property(ui,"modulate:a",1.0,.18)

func artwork(parent: Node, rect: Rect2, texture := Crystal.OBSERVATORY) -> TextureRect:
	var art := TextureRect.new()
	art.texture = texture
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.position = rect.position
	art.size = rect.size
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(art)
	return art

func ornament(parent: Node, name: String, rect: Rect2) -> TextureRect:
	var image := artwork(parent,rect,Crystal.OBJECTS[name])
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	return image

func illustrated_button(rect: Rect2, icon: String, text: String, action: Callable) -> void:
	var tile := button(ui,text,rect,action)
	tile.add_theme_color_override("font_color",Color.TRANSPARENT)
	tile.add_theme_color_override("font_hover_color",Color.TRANSPARENT)
	tile.add_theme_color_override("font_pressed_color",Color.TRANSPARENT)
	tile.add_theme_color_override("font_focus_color",Color.TRANSPARENT)
	ornament(tile,icon,Rect2(14,6,104,rect.size.y-12))
	label(tile,text,19,Vector2(116,8),Vector2(rect.size.x-123,rect.size.y-16),WHITE,true,HORIZONTAL_ALIGNMENT_LEFT)

func display_title(text: String, font_size: int, rect: Rect2) -> Label:
	var title := label(ui,text,font_size,rect.position,rect.size,WHITE)
	title.add_theme_font_override("font",Crystal.DISPLAY)
	title.add_theme_constant_override("outline_size",6)
	title.add_theme_color_override("font_outline_color",Color("0a1026"))
	return title

func header(title: String, subtitle := "") -> void:
	var exit_action := leave_shop if screen in ["shop","premium"] else menu
	if screen == "parent_gate": exit_action = premium_shop
	if screen == "crystal_themes": exit_action = shop
	if screen == "season": exit_action = progress_screen
	button(ui,"‹",Rect2(44,60,68,68),exit_action).tooltip_text = t("Wróć","Back")
	display_title(title,29,Rect2(130,60,460,68))
	if not subtitle.is_empty(): label(ui,subtitle,17,Vector2(44,142),Vector2(632,42),MUTED)

func can_resume() -> bool:
	var saved: Dictionary = Store.data.session
	return not saved.is_empty() and not saved.get("ended",true)

func menu() -> void:
	shop_from_reward = false
	change("menu")
	artwork(ui,Rect2(0,83,720,1080))
	panel(ui,Rect2(38,28,175,51))
	label(ui,"◈  "+str(int(Store.data.coins)),20,Vector2(50,28),Vector2(151,51),Crystal.GOLD,true)
	button(ui,"◆  "+str(int(Store.data.crystals)),Rect2(227,28,175,51),crystal_themes).tooltip_text=t("Kryształy","Crystals")
	button(ui,t("Ustawienia","Settings"),Rect2(518,28,164,51),settings).add_theme_font_size_override("font_size",16)
	display_title("Neon Block Master",48,Rect2(25,92,670,77))
	label(ui,"C R Y S T A L   E D I T I O N",18,Vector2(40,159),Vector2(640,42),Crystal.GOLD,true)
	var next := next_campaign_level()
	button(ui,t("Graj — poziom %d  →","Play — level %d  →") % next,Rect2(66,660,588,92),play_campaign,true).add_theme_font_size_override("font_size",28)
	ornament(ui,"crown",Rect2(58,629,100,105))
	illustrated_button(Rect2(42,769,310,101),"map",t("Mapa kampanii","Campaign map"),campaign_map)
	illustrated_button(Rect2(368,769,310,101),"modes",t("Tryby gry","Game modes"),modes)
	illustrated_button(Rect2(42,878,310,91),"daily",t("Wyzwanie dnia","Daily challenge"),daily_screen)
	illustrated_button(Rect2(368,878,310,91),"chest",t("Sklep","Shop"),shop)
	button(ui,t("Pomocnicy","Boosters"),Rect2(42,977,310,68),func(): boosters(false))
	button(ui,t("Statystyki","Statistics"),Rect2(368,977,310,68),stats)
	button(ui,t("Misje i nagrody","Missions & rewards"),Rect2(42,1063,310,64),progress_screen).add_theme_font_size_override("font_size",19)
	button(ui,t("Jak grać i prywatność","How to play & privacy"),Rect2(368,1063,310,64),info).add_theme_font_size_override("font_size",17)
	if OS.has_feature("ads_test") or AppConfig.internal_test():
		label(ui,t("Reklamy demonstracyjne Google","Google demo advertisements"),15,Vector2(36,1175),Vector2(648,30),MUTED)

func campaign_map(page := -1) -> void:
	change("campaign_map")
	var art := artwork(ui,Rect2(0,46,720,1150),Crystal.TERRACES)
	art.modulate = Color(.58,.65,.80,.83)
	header(t("Mapa kampanii","Campaign map"))
	var next := next_campaign_level()
	var worlds := Campaign.chapters()
	var world := page
	if world<0:
		for index in worlds.size():
			if int(worlds[index].levels.back().id)>=next:
				world = index
				break
	world = clampi(world,0,worlds.size()-1)
	var chapter: Dictionary = worlds[world]
	var unlocked := next>=int(chapter.levels.front().id)
	label(ui,chapter.title[Store.data.settings.language],24,Vector2(44,135),Vector2(632,50),Crystal.GOLD,true)
	label(ui,t("Świat %d z %d","World %d of %d") % [world+1,worlds.size()] if unlocked else t("Świat zablokowany","World locked"),16,Vector2(44,179),Vector2(632,32),MUTED)
	var track := Line2D.new()
	var route := Curve2D.new()
	track.default_color = Color("a6e4ff")
	track.width = 5
	track.antialiased = true
	track.begin_cap_mode = Line2D.LINE_CAP_ROUND
	track.end_cap_mode = Line2D.LINE_CAP_ROUND
	track.joint_mode = Line2D.LINE_JOINT_ROUND
	ui.add_child(track)
	var levels: Array = chapter.levels
	var completed: Array = Store.data.campaign.completed
	var offsets := [0,102,216,330,286,174,60,8,147,322]
	for index in levels.size():
		var entry: Dictionary = levels[index]
		var id := int(entry.id)
		var center := Vector2(169+offsets[index],250+index*91)
		route.add_point(center,Vector2(0,-38),Vector2(0,38))
		var done := completed.any(func(level): return int(level)==id)
		var stars := int(Store.data.campaign.stars.get(str(id),0))
		var locked := not done and id!=next
		var platform := ornament(ui,"island",Rect2(center-Vector2(94,57),Vector2(188,119)))
		if locked: platform.modulate = Color(.50,.57,.75,.88)
		var marker := str(id)+"  ✓" if done and stars==0 else str(id)
		var level_button := button(ui,marker,Rect2(center-Vector2(55,39),Vector2(110,78)),func():
			if id==next: play_campaign()
			else: request_campaign_replay(id),id==next,locked)
		level_button.tooltip_text = entry.title[Store.data.settings.language]
		var node_style := StyleBoxEmpty.new()
		level_button.add_theme_stylebox_override("normal",node_style)
		level_button.add_theme_stylebox_override("hover",node_style)
		level_button.add_theme_stylebox_override("pressed",node_style)
		level_button.add_theme_stylebox_override("disabled",node_style)
		level_button.add_theme_color_override("font_outline_color",Color("071327"))
		level_button.add_theme_constant_override("outline_size",6)
		level_button.add_theme_color_override("font_disabled_color",Color("d4e4ff"))
		if id==next:
			label(ui,t("GRAJ","PLAY"),13,center+Vector2(-55,35),Vector2(110,25),Crystal.GOLD,true)
		if stars>0:
			label(ui,"★".repeat(stars)+"☆".repeat(3-stars),16,center+Vector2(-53,30),Vector2(106,24),Crystal.GOLD)
	track.points = route.get_baked_points()
	button(ui,"‹",Rect2(44,1148,75,60),func(): campaign_map(world-1),false,world==0).tooltip_text=t("Poprzedni świat","Previous world")
	button(ui,"›",Rect2(601,1148,75,60),func(): campaign_map(world+1),false,world==worlds.size()-1).tooltip_text=t("Następny świat","Next world")
	label(ui,t("Ukończ świat, aby odblokować kolejny","Finish a world to unlock the next one"),16,Vector2(128,1151),Vector2(464,56),MUTED)

func request_campaign_replay(id: int) -> void:
	var session: Dictionary = Store.data.campaign.session
	if not session.is_empty() and not session.get("ended", true):
		modal(t("Powtórzyć poziom?","Replay this level?"),t("Powtórka zastąpi obecną próbę kampanii.","Replaying replaces your current campaign attempt."),[
			[t("Powtórz poziom","Replay level"),func(): start_campaign(id)],
			[t("Anuluj","Cancel"),func(): clear_nodes(overlay)]])
	else:
		start_campaign(id)

func modes() -> void:
	change("modes")
	header(t("Twój rytm gry","Your way to play"),t("Wybierz wyzwanie. Ułóż swój rekord.","Pick a challenge. Build your best."))
	var names := ["CLASSIC","TIME ATTACK","DAILY CHALLENGE"]
	var details := [t("Bez pośpiechu. Bez końca. Tylko Ty i plansza.","No rush. No end. Just you and the board."),t("3 minuty. Wiele linii = dodatkowe sekundy.","3 minutes. Clear multiple lines for extra time."),t("Ta sama data. Ten sam układ. Nowy cel.","Same date. Same sequence. A fresh goal.")]
	for i in 3:
		var y := 235+i*253
		panel(ui,Rect2(44,y,632,218))
		label(ui,"0"+str(i+1)+" / "+names[i],25,Vector2(70,y+22),Vector2(580,40),CYAN if i==0 else PURPLE,true,HORIZONTAL_ALIGNMENT_LEFT)
		label(ui,details[i],17,Vector2(70,y+74),Vector2(580,40),MUTED,false,HORIZONTAL_ALIGNMENT_LEFT)
		var mode: String = ["classic","time","daily"][i]
		button(ui,t("Rozpocznij  →","Start  →"),Rect2(70,y+132,580,62),func(): request_start(mode),i==0)
	if can_resume():
		button(ui,t("Wznów dodatkowy tryb","Continue extra mode"),Rect2(44,1060,632,64),resume_game)
		label(ui,t("Nowa gra zastąpi zapisany postęp — potwierdzisz wybór.","Starting a new game replaces your save — confirmation follows."),15,Vector2(44,1140),Vector2(632,60),MUTED)

func request_start(mode: String) -> void:
	if can_resume():
		modal(t("Rozpocząć nową grę?","Start a new game?"),t("Obecny zapis rozgrywki zostanie zastąpiony.","Your current saved run will be replaced."),[
			[t("Nowa gra","New game"),func(): new_game(mode)],
			[t("Wznów zapis","Resume saved run"),resume_game],
			[t("Anuluj","Cancel"),func(): clear_nodes(overlay)]])
	else: new_game(mode)

func new_game(mode: String) -> void:
	finalize_departed_run()
	finalize_departed_run(Board.restore(Store.data.session))
	Store.data.result_bonus = {}
	model = Board.new()
	model.begin(mode,Store.today())
	Analytics.record("level_start",{"mode":mode})
	model.run_id=Crypto.new().generate_random_bytes(16).hex_encode()
	Store.bind_followup(run_key(),model.mode,0)
	checkpoint()
	game_screen()

func resume_game() -> void:
	model = Board.restore(Store.data.session)
	if model == null:
		Store.data.session = {}
		Store.save()
		menu()
		return
	if model.run_id.is_empty(): model.run_id=Crypto.new().generate_random_bytes(16).hex_encode()
	Store.bind_followup(run_key(),model.mode,0)
	checkpoint()
	game_screen()
	if model.remaining <= 0 and model.mode == "time": finish()
	elif not model.has_moves(): no_moves()

func run_key() -> String:
	return "campaign:"+str(model.campaign.attempt) if model.mode=="campaign" else str(model.run_id)

func game_screen() -> void:
	rotate_selecting=false
	view.rotate_slots=[]
	resume_transition_on_focus=false
	change("game")
	if view.model!=model: view.reset_effects()
	view.model = model
	view.active = true
	panel(ui,Rect2(36,82,648,94))
	if model.mode=="campaign":
		var definition := Campaign.definition(int(model.campaign.level))
		label(ui,t("POZIOM %d · ","LEVEL %d · ") % int(model.campaign.level)+definition.title[Store.data.settings.language],22,Vector2(38,26),Vector2(560,45),CYAN,true,HORIZONTAL_ALIGNMENT_LEFT)
		button(ui,"Ⅱ",Rect2(614,22,68,56),pause_game)
		ornament(ui,"crown",Rect2(47,93,76,72))
		score_label = label(ui,str(model.score),30,Vector2(122,103),Vector2(144,48),WHITE,true,HORIZONTAL_ALIGNMENT_LEFT)
		sub_label = label(ui,"",18,Vector2(216,85),Vector2(460,88),WHITE)
		sub_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	else:
		label(ui,model.mode.replace("time","time attack").to_upper(),16,Vector2(38,28),Vector2(470,28),CYAN,true,HORIZONTAL_ALIGNMENT_LEFT)
		button(ui,"Ⅱ",Rect2(614,22,68,56),pause_game).tooltip_text = t("Pauza","Pause")
		if model.mode=="time": ornament(ui,"watch",Rect2(563,92,77,76))
		label(ui,t("WYNIK","SCORE"),13,Vector2(58,85),Vector2(300,25),MUTED,false,HORIZONTAL_ALIGNMENT_LEFT)
		score_label = label(ui,str(model.score),40,Vector2(58,105),Vector2(340,55),WHITE,true,HORIZONTAL_ALIGNMENT_LEFT)
		label(ui,t("REKORD","BEST"),13,Vector2(408,86),Vector2(164,25),MUTED)
		label(ui,str(int(Store.data.best[model.mode])),27,Vector2(408,98),Vector2(164,43),PURPLE,true)
		sub_label = label(ui,"",16,Vector2(36,151),Vector2(648,27),CYAN)
	game_instruction = label(ui,t("Przeciągnij figurę. Puść na podświetlonych polach.","Drag a block. Release on the highlighted cells."),17,Vector2(36,855),Vector2(648,64),MUTED)
	game_instruction.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	game_instruction.visible = not Store.data.tutorial_done
	notice.position = Vector2(36,855)
	notice.size = Vector2(648,64)
	if model.mode=="campaign":
		var hint: String = Campaign.definition(int(model.campaign.level)).hint[Store.data.settings.language]
		if failure_hammer_mode or int(model.campaign.get("bonus_hammer",0))>0 or model.campaign.get("hammer_hint_seen",false):
			hammer_button = boost_button(preload("res://assets/ui/hammer.svg"),hammer_count(),Rect2(44,1140,306,72),select_hammer,hammer_count()<1,t("Młotek tej próby","This attempt's hammer"))
			hammer_button.text = t("Młotek ×%d","Hammer ×%d") % hammer_count()
			hammer_button.add_theme_font_size_override("font_size",20)
			label(ui,t("Z Twojego plecaka","From your inventory") if failure_hammer_mode and failure_hammer_from_stock else t("Plecak: %d młotków\nBonus tylko w tej próbie","Inventory: %d hammers\nBonus only in this attempt") % int(Store.data.boosts.hammer),16,Vector2(370,1140),Vector2(306,72),MUTED)
		else: label(ui,hint,19,Vector2(44,1134),Vector2(632,94),MUTED).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	elif model.mode!="daily":
		hammer_button = boost_button(preload("res://assets/ui/hammer.svg"),int(Store.data.boosts.hammer),Rect2(42,1150,190,64),select_hammer,Store.data.boosts.hammer<1,t("Młotek 3×3","3×3 Hammer"))
		boost_button(preload("res://assets/ui/shuffle.svg"),int(Store.data.boosts.shuffle),Rect2(265,1150,190,64),use_shuffle,Store.data.boosts.shuffle<1,t("Zmiana figur","Shuffle pieces"))
		button(ui,t("Boostery","Boosters"),Rect2(488,1150,190,64),func(): open_tactical(),true).add_theme_font_size_override("font_size",19)
		label(ui,t("Młotek","Hammer"),14,Vector2(42,1220),Vector2(190,28),MUTED)
		label(ui,t("Zmiana","Shuffle"),14,Vector2(265,1220),Vector2(190,28),MUTED)
	else:
		label(ui,t("Daily • te same zasady dla wszystkich","Daily • the same rules for everyone"),16,Vector2(36,1160),Vector2(648,48),MUTED)
	if model.mode!="daily":
		game_instruction.size.x=365;notice.size.x=365
		button(ui,t("Boostery · %d","Boosters · %d") % total_boosters(),Rect2(420,858,258,52),func(): open_tactical(),true).add_theme_font_size_override("font_size",17)
	update_hud()

func boost_button(texture: Texture2D, count: int, rect: Rect2, action: Callable, disabled: bool, hint: String) -> Button:
	var control := button(ui,"×"+str(count),rect,action,false,disabled)
	control.add_theme_font_size_override("font_size",25)
	control.alignment = HORIZONTAL_ALIGNMENT_RIGHT
	control.tooltip_text = hint
	var icon := TextureRect.new()
	icon.texture = texture
	icon.position = Vector2(18,10)
	icon.size = Vector2(44,44)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.size = Vector2(44,44)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	control.add_child(icon)
	return control

func update_hud() -> void:
	if screen != "game" or not is_instance_valid(score_label): return
	score_label.text = str(model.score)
	if model.mode=="campaign":
		score_label.text += t(" pkt"," pts")
		sub_label.text = Campaign.goals_text(model,Store.data.settings.language)+t("\nRuchy: %d","\nMoves: %d") % maxi(0,int(model.campaign.limit)-model.moves)
	elif model.mode == "time":
		var seconds := ceili(model.remaining)
		sub_label.text = "%02d:%02d" % [seconds/60,seconds%60]+("  •  COMBO ×"+str(model.combo) if model.combo>1 else "")
		sub_label.modulate = Color("ff738e") if seconds < 30 else WHITE
	elif model.mode == "daily": sub_label.text = model.day+"   /   "+str(model.score)+" / "+str(model.target)
	else: sub_label.text = "COMBO ×"+str(model.combo) if model.combo>1 else ""

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		back()
		get_viewport().set_input_as_handled()
		return
	if screen != "game" or Ads.fullscreen: return
	var pos := Vector2.ZERO
	var pressed := false
	var released := false
	if event is InputEventScreenTouch:
		if touch_id >= 0 and event.index != touch_id:
			get_viewport().set_input_as_handled()
			return
		if event.canceled and touch_id==event.index:
			cancel_drag()
			get_viewport().set_input_as_handled()
			return
		pos = stage.get_global_transform().affine_inverse()*event.position
		pressed = event.pressed
		released = not event.pressed
	elif event is InputEventScreenDrag:
		if event.index != touch_id: return
		pos = stage.get_global_transform().affine_inverse()*event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if touch_id >= 0 or Time.get_ticks_msec()<suppress_mouse_until:
			get_viewport().set_input_as_handled()
			return
		pos = stage.get_global_transform().affine_inverse()*event.position
		pressed = event.pressed
		released = not event.pressed
	elif event is InputEventMouseMotion:
		if touch_id >= 0 or Time.get_ticks_msec()<suppress_mouse_until:
			get_viewport().set_input_as_handled()
			return
		pos = stage.get_global_transform().affine_inverse()*event.position
	else: return
	if rotate_selecting:
		if pressed:
			for slot in 3:
				if view.tray_rect(slot).has_point(pos):
					if event is InputEventScreenTouch: suppress_mouse_until=Time.get_ticks_msec()+350
					if model.can_rotate(slot): rotation_preview(slot)
					else: toast(t("Ta figura się nie zmieni. Nie zużyto obrotu.","This shape would not change. No rotation spent."))
		get_viewport().set_input_as_handled()
		return
	if hammer_aim:
		var cell := Vector2i(((pos-View.ORIGIN)/View.CELL).floor())
		var inside := cell.x>=0 and cell.x<8 and cell.y>=0 and cell.y<8
		if pressed and inside:
			hammer_touch = true
			if event is InputEventScreenTouch: touch_id = event.index
		if hammer_touch:
			view.hammer_preview = cell if inside else Vector2i(-1,-1)
			view.queue_redraw()
			if released:
				hammer_touch = false
				touch_id = -1
				if inside: use_hammer(cell)
			get_viewport().set_input_as_handled()
		return
	if pressed:
		for i in 3:
			if not model.hand[i].is_empty() and view.tray_rect(i).has_point(pos):
				view.drag = i
				drag_has_motion = false
				notice.text = ""
				toast_time = 0
				if is_instance_valid(game_instruction): game_instruction.hide()
				if event is InputEventScreenTouch: touch_id = event.index
				Ads.dragging = true
				break
	if view.drag < 0: return
	get_viewport().set_input_as_handled()
	if touch_id>=0: suppress_mouse_until = Time.get_ticks_msec()+250
	# Keep the preview target on release, even when touch-up coordinates jitter.
	if not released or not drag_has_motion:
		view.pointer = pos
		view.update_anchor()
	if event is InputEventScreenDrag or event is InputEventMouseMotion: drag_has_motion = true
	if released:
		var at: Vector2i = view.anchor
		var index: int = view.drag
		var inside: bool = view.anchor_inside_board()
		cancel_drag()
		var over_tray := false
		for slot in 3: over_tray = over_tray or view.tray_rect(slot).has_point(pos)
		var drop_area := Rect2(View.ORIGIN,Vector2(View.CELL*8,View.TRAY_Y-View.ORIGIN.y))
		if inside and not over_tray and drop_area.has_point(pos): apply_move(index,at)
		get_viewport().set_input_as_handled()

func cancel_drag() -> void:
	hammer_touch = false
	if view!=null: view.hammer_preview = Vector2i(-1,-1)
	if touch_id>=0: suppress_mouse_until = Time.get_ticks_msec()+250
	if view != null:
		view.drag = -1
		view.queue_redraw()
	touch_id = -1
	Ads.dragging = false
	drag_has_motion = false
	if screen=="game" and is_instance_valid(game_instruction): game_instruction.visible = hammer_aim or not Store.data.tutorial_done

func apply_move(index: int, at: Vector2i) -> void:
	var result := model.place(index,at)
	if result.is_empty():
		toast(t("Ta figura tutaj nie pasuje","This block doesn't fit here"))
		return
	Store.first_move(run_key())
	Store.data.stats.moves += 1
	Store.data.stats.lines += result.lines
	Store.data.stats.points += result.points
	if not Store.data.tutorial_done: Analytics.record("tutorial_complete")
	Store.data.tutorial_done = true
	if is_instance_valid(game_instruction): game_instruction.hide()
	Sound.haptic()
	Sound.play("combo" if model.combo > 1 or result.lines>1 else ("clear" if result.lines>0 else "place"))
	if not Store.data.settings.get("reduced_motion",false):
		view.land(result.placed)
		view.burst(result.cleared,result.rows,result.columns)
	view.queue_redraw()
	if result.lines > 0:
		toast("+"+str(result.points)+t(" • Linie: %d"," • Lines: %d") % result.lines+(" • COMBO ×"+str(model.combo) if model.combo>1 else "")+("  +"+str(result.seconds)+"s" if result.seconds>0 else ""))
	update_hud()
	checkpoint()
	if model.mode=="campaign":
		if Campaign.won(model): campaign_win()
		elif Campaign.failed(model): campaign_failure()
	elif model.mode == "daily" and model.score >= model.target: finish(true)
	elif not model.has_moves(): no_moves()

func checkpoint() -> void:
	if model != null:
		if model.mode=="campaign": Store.data.campaign.session = model.snapshot()
		else: Store.data.session = model.snapshot()
	Store.save()
	if not Store.save_ok and notice != null: toast(t("Nie udało się zapisać. Sprawdź wolne miejsce.","Save failed. Check your free storage."))

func _process(delta: float) -> void:
	ad_ui_clock += delta
	if ad_ui_clock>=1:
		ad_ui_clock = 0
		if is_instance_valid(ad_state_label): ad_state_label.text = (Ads.automatic_status_text()+"\n\nZ nagrodą / Rewarded: "+Ads.status_text()) if screen=="ad_status" else Ads.status_text()
		if is_instance_valid(ad_detail_label): ad_detail_label.text = Ads.details_text()
		if screen=="boosters" and is_instance_valid(rescue_ad_button): update_rescue_ad_button()
		if screen=="campaign_rescue": update_campaign_reward_button()
		if screen in ["result","daily"]: update_daily_double_button()
		if screen=="tactical": update_tactical_offer()
		if screen=="tester" and is_instance_valid(tester_report_label): tester_report_label.text = Store.tester_details()+"\n\n"+Ads.details_text()
	if toast_time > 0:
		toast_time -= delta
		if toast_time <= 0:
			notice.text = ""
			if screen=="game" and is_instance_valid(game_instruction): game_instruction.visible = hammer_aim or not Store.data.tutorial_done
	if screen != "game" or model == null or Ads.fullscreen or not app_active or model.ended: return
	if model.mode=="campaign" and model.campaign.failed: return
	Ads.add_active_time(minf(delta,model.remaining) if model.mode=="time" else delta)
	if model.mode == "time":
		model.remaining = maxf(0,model.remaining-delta)
		update_hud()
		if model.remaining <= 0: finish()
	save_clock += delta
	if save_clock > 5:
		save_clock = 0
		checkpoint()

func pause_game() -> void:
	if screen != "game": return
	cancel_drag()
	checkpoint()
	screen = "pause"
	view.active = false
	modal(t("Chwila oddechu","Take a breath"),t("Twój postęp jest zapisany.","Your progress is saved."),[
		[t("Wznów","Resume"),game_screen],
		[t("Menu główne","Main menu"),menu]])

func modal(title: String, body: String, actions: Array) -> void:
	clear_nodes(overlay)
	var shade := ColorRect.new()
	shade.size = Vector2(720,1280)
	shade.color = Color(0.015,.025,.06,.93)
	overlay.add_child(shade)
	var height := 220+actions.size()*92
	var y := (1280-height)/2
	panel(overlay,Rect2(44,y,632,height))
	label(overlay,title,29,Vector2(66,y+25),Vector2(588,60),WHITE,true)
	label(overlay,body,17,Vector2(66,y+97),Vector2(588,60),MUTED).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for i in actions.size(): button(overlay,actions[i][0],Rect2(76,y+182+i*92,568,70),actions[i][1],i==0,actions[i][2] if actions[i].size()>2 else false)

func finish(success := false) -> void:
	if model.mode=="campaign":
		if Campaign.won(model): campaign_win()
		else: campaign_failure()
		return
	if model.ended: return
	cancel_drag()
	model.ended = true
	Analytics.record("level_complete" if success or model.mode=="time" and model.remaining<=0 else "level_fail",{"mode":model.mode})
	Store.data.stats.games += 1
	if model.run_id.is_empty(): model.run_id=Crypto.new().generate_random_bytes(16).hex_encode()
	# A revivable loss is finalized only after the player chooses to leave it.
	if success or model.mode=="daily" or (model.mode=="time" and model.remaining<=0):
		if not model.completion_recorded: Store.record_completed_run(run_key())
		model.completion_recorded=true
	result_reward = 0
	if model.score > Store.data.best[model.mode]:
		Store.data.best[model.mode] = model.score
		if not model.revived:
			Store.data.coins += 10
			result_reward += 10
	if success: result_reward += Store.daily_reward(model.day)
	Store.prepare_result_bonus(0 if model.mode=="daily" else result_reward)
	checkpoint()
	Sound.play("combo" if success else "end")
	result_screen()

func result_screen() -> void:
	if model.mode=="campaign":
		campaign_result()
		return
	change("result")
	var success := model.mode=="daily" and model.score>=model.target
	label(ui,t("WYZWANIE UKOŃCZONE","CHALLENGE COMPLETE") if success else t("TWÓJ WYNIK","YOUR SCORE"),20,Vector2(44,155),Vector2(632,50),CYAN,true)
	label(ui,str(model.score),96,Vector2(44,252),Vector2(632,135),WHITE,true)
	label(ui,t("punktów","points"),22,Vector2(44,391),Vector2(632,44),MUTED)
	label(ui,t("Rekord: ","Best: ")+str(int(Store.data.best[model.mode])),26,Vector2(44,466),Vector2(632,48),PURPLE,true)
	label(ui,"+"+str(result_reward)+" NEON COINS",20,Vector2(44,544),Vector2(632,44),CYAN)
	label(ui,t("Pieczątki Daily · %d z 5","Daily stamps · %d of 5") % mini(5,Store.daily_stamps()) if success else t("Ruchy: %d  •  Linie: %d","Moves: %d  •  Lines: %d") % [model.moves,model.lines],18,Vector2(48,590),Vector2(624,36),MUTED)
	button(ui,t("Jeszcze raz","Play again"),Rect2(48,655,624,74),func():
		result_next(model.mode),true)
	if model.mode!="daily" and Store.data.boosts.hammer>0 and not (model.mode=="time" and model.remaining<=0):
		button(ui,t("Użyj posiadanego młotka ×%d","Use an owned hammer ×%d") % int(Store.data.boosts.hammer),Rect2(60,745,600,62),resume_result_hammer).add_theme_font_size_override("font_size",20)
	var can_revive := AppConfig.advertising_enabled() and not model.revived and model.mode!="daily" and not (model.mode=="time" and model.remaining<=0)
	if can_revive:
		button(ui,t("Reklama: druga szansa","Watch ad: second chance"),Rect2(60,824,600,66),revive_with_ad,false,not Ads.reward_available())
		label(ui,t("Usuwa środkowe 4 rzędy. Raz na rozgrywkę.","Clears the middle 4 rows. Once per run."),16,Vector2(44,902),Vector2(632,44),MUTED)
		if not Ads.reward_available(): label(ui,t("Reklama jest teraz niedostępna.","No ad is available right now."),16,Vector2(44,945),Vector2(632,36),MUTED)
	if success and "tidal" in Store.data.themes:
		theme_preview("tidal",Rect2(88,760,544,100))
		button(ui,t("Użyj motywu TIDAL","Use TIDAL theme"),Rect2(60,885,600,66),func(): Store.purchase("tidal",-1); result_screen(),true)
	button(ui,t("Menu główne","Main menu"),Rect2(48,984,624,78),menu)
	var bonus: Dictionary = Store.data.result_bonus
	if model.mode!="daily" and not bonus.is_empty() and not bonus.claimed:
		var caption := t("Reklama · +%d monet za rekord","Ad · +%d record coins") % int(bonus.amount)
		button(ui,caption,Rect2(60,1082,600,76),double_reward,false,not Ads.reward_available())
	if success:
		add_daily_double_offer(Rect2(60,1082,600,76))
		label(ui,t("Podwaja nagrodę Daily (80 monet). Rekord liczy się osobno.","Doubles the Daily reward (80 coins). Record rewards are separate."),16,Vector2(44,1170),Vector2(632,60),MUTED).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func revive_with_ad() -> void:
	var key:=run_key()
	var counted: bool=model.ended
	Ads.reward(func():
		if model!=null and run_key()==key and model.revive():
			if counted: Store.data.stats.games = maxi(0,int(Store.data.stats.games)-1)
			checkpoint()
			game_screen(),"rescue")

func daily_screen() -> void:
	change("daily")
	header(t("Wyzwanie dnia","Daily challenge"),Store.today())
	var daily := Board.new()
	daily.begin("daily",Store.today())
	panel(ui,Rect2(44,216,632,220))
	label(ui,t("DZISIEJSZY CEL","TODAY'S GOAL"),16,Vector2(70,240),Vector2(580,40),CYAN,true)
	label(ui,str(daily.target)+t(" punktów"," points"),40,Vector2(70,293),Vector2(580,62),WHITE,true)
	label(ui,t("Nagroda: 80 Neon Coins • raz dziennie","Reward: 80 Neon Coins • once per day"),18,Vector2(70,365),Vector2(580,44),MUTED)
	button(ui,t("Ukończono ✓ — zagraj ponownie","Completed ✓ — play again") if Store.data.daily.get(Store.today(),false) else t("Podejmij wyzwanie","Accept challenge"),Rect2(44,450,632,70),func(): request_start("daily"),true)
	add_daily_double_offer(Rect2(44,528,632,54))
	var stamps := Store.daily_stamps()
	panel(ui,Rect2(44,595,632,450))
	label(ui,t("PIECZĄTKI · %d z 5","STAMPS · %d of 5") % mini(5,stamps),29,Vector2(64,617),Vector2(592,52),CYAN,true)
	label(ui,t("Pięć różnych ukończonych dni. Przerwy nie kasują postępu.","Five different completed days. Skipping a day keeps your progress."),18,Vector2(70,675),Vector2(580,70),MUTED).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for i in 5:
		var stamp := panel(ui,Rect2(96+i*108,765,96,55))
		stamp.add_theme_stylebox_override("panel",style(CYAN.darkened(.7) if i<stamps else Color("14283e"),CYAN if i<stamps else MUTED,15))
		label(ui,"✓" if i<stamps else str(i+1),25,Vector2(96+i*108,765),Vector2(96,55),CYAN if i<stamps else MUTED,true)
	theme_preview("tidal",Rect2(82,845,556,112))
	label(ui,"TIDAL",22,Vector2(70,976),Vector2(580,40),CYAN,true)
	if "tidal" in Store.data.themes:
		button(ui,t("Użyj motywu TIDAL","Use TIDAL theme"),Rect2(44,1080,632,76),func(): Store.purchase("tidal",-1); daily_screen(),true)
	else: label(ui,t("Nagroda kosmetyczna • każdy dzień liczy się raz","Cosmetic reward • each date counts once"),17,Vector2(44,1095),Vector2(632,50),MUTED)
	label(ui,t("Daty z zegara urządzenia • zapis lokalny","Dates from device clock • local save"),15,Vector2(44,1190),Vector2(632,38),MUTED)

func progress_screen() -> void:
	Store.update_week()
	change("progress")
	header(t("Misje i nagrody","Missions & rewards"))
	var progress: Dictionary = Store.data.crystal_progress
	var profile := t("Poziom gracza %d · Seria %d dni","Player level %d · %d-day streak") % [Store.player_level(),int(progress.streak)]
	label(ui,profile,19,Vector2(44,144),Vector2(632,54),Crystal.GOLD,true)
	var language := 0 if Store.data.settings.language=="pl" else 1
	var missions := [
		["weekly",["Skrzynia tygodniowa","Weekly chest"],["Zakończ %d partii · %d/%d","Finish %d runs · %d/%d"][language] % [Progress.WEEK_TARGET,int(progress.week_runs),Progress.WEEK_TARGET],progress.week_claimed],
		["chapter",["Pierwsze światło","First light"],t("Ukończ 10. poziom kampanii","Complete campaign level 10"),progress.chapter_claimed],
		["streak",["Siedem dni z rzędu","Seven days in a row"],t("Najlepsza seria · %d/7","Best streak · %d/7") % mini(7,int(progress.best_streak)),progress.streak_claimed],
	]
	for index in missions.size():
		var entry: Array = missions[index]
		var id: String = entry[0]
		var y := 219+index*247
		panel(ui,Rect2(44,y,632,219))
		display_title(entry[1][language],26,Rect2(60,y+16,600,50))
		label(ui,entry[2],18,Vector2(60,y+73),Vector2(600,44),MUTED)
		var ready := Store.reward_ready(id)
		var text := t("Odebrano ✓","Claimed ✓") if entry[3] else t("Odbierz %d monet","Claim %d coins") % Progress.REWARDS[id]
		button(ui,text,Rect2(82,y+136,556,57),func():
			if Store.claim_progress_reward(id):
				Sound.play("combo")
				progress_screen()
				toast(t("Nagroda zapisana","Reward saved")),ready,not ready)
	var date := Store.today()
	var available := Store.rewarded_chest_available(date)
	var chest_caption := t("Reklama · skrzynia z 25 monetami","Ad · chest with 25 coins") if available else t("Skrzynia reklamowa dziś odebrana","Ad chest already claimed today")
	ad_chest_button = button(ui,chest_caption,Rect2(44,969,632,66),func():
		Ads.reward(func():
			if Store.claim_rewarded_chest(date) and screen=="progress":
				progress_screen()
				toast(t("Skrzynia zapisana · +25 monet","Chest saved · +25 coins")),"chest"),false,not available or not Ads.reward_available())
	label(ui,t("Nagrody zapisują się na tym urządzeniu","Rewards are saved on this device"),16,Vector2(44,1048),Vector2(632,39),MUTED)
	button(ui,t("Wydarzenie sezonu","Season event"),Rect2(44,1102,632,65),season_screen)

func season_screen() -> void:
	change("season")
	var art := artwork(ui,Rect2(0,125,720,1080))
	art.modulate = Color(.68,.70,.90,.80)
	header(t("Kryształowy sezon","Crystal season"))
	var month: String = Store.today().left(7)
	label(ui,month,17,Vector2(44,143),Vector2(632,45),Crystal.GOLD,true)
	panel(ui,Rect2(44,584,632,260))
	display_title(t("Pięć dni wyzwań","Five days of challenges"),31,Rect2(64,605,592,62))
	label(ui,t("Zalicz pięć różnych wyzwań dnia w tym miesiącu.","Complete five different Daily challenges this month."),18,Vector2(67,676),Vector2(586,66),WHITE).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label(ui,t("Ukończone %d z %d","Completed %d of %d") % [mini(Progress.SEASON_TARGET,Store.season_stamps()),Progress.SEASON_TARGET],21,Vector2(64,759),Vector2(592,50),Crystal.GOLD,true)
	button(ui,t("Dzisiejsze wyzwanie","Today's challenge"),Rect2(44,888,632,72),daily_screen,true)
	var claimed: bool = Store.data.crystal_progress.get("season_claimed","")==month
	var caption := t("Nagroda odebrana ✓","Reward claimed ✓") if claimed else t("Odbierz %d monet","Claim %d coins") % Progress.REWARDS.season
	button(ui,caption,Rect2(44,979,632,66),func():
		if Store.claim_progress_reward("season"):
			season_screen()
			toast(t("Nagroda sezonu zapisana","Season reward saved")),false,not Store.reward_ready("season"))

func stats() -> void:
	change("stats")
	header(t("Twoje rekordy","Your personal bests"),t("Liczy się każdy kolejny ruch.","Every next move counts."))
	for i in 3:
		var mode: String = ["classic","time","daily"][i]
		var y := 230+i*160
		panel(ui,Rect2(44,y,632,130))
		label(ui,mode.to_upper(),18,Vector2(70,y+16),Vector2(400,38),MUTED,false,HORIZONTAL_ALIGNMENT_LEFT)
		label(ui,str(int(Store.data.best[mode])),36,Vector2(70,y+57),Vector2(580,55),CYAN,true,HORIZONTAL_ALIGNMENT_LEFT)
	var s: Dictionary = Store.data.stats
	var values := [t("Ukończone gry","Completed games")+": "+str(int(s.games)),t("Ułożone figury","Blocks placed")+": "+str(int(s.moves)),t("Usunięte linie","Lines cleared")+": "+str(int(s.lines)),t("Łączne punkty","Lifetime points")+": "+str(int(s.points))]
	for i in values.size(): label(ui,values[i],22,Vector2(70,780+i*76),Vector2(580,52),WHITE,false,HORIZONTAL_ALIGNMENT_LEFT)

func leave_shop() -> void:
	if shop_from_reward:
		shop_from_reward = false
		campaign_result()
	else:
		menu()

func shop() -> void:
	if not screen in ["shop","premium","crystal_themes"]: Analytics.record("shop_open")
	change("shop")
	header(t("Kolekcja kryształów","Crystal collection"))
	shop_tabs("themes")
	var items := [["neon","NEON ORIGINAL",0,false,CYAN],["aurora","AURORA",120,false,Color("9df6c4")],["sunset","SUNSET",180,false,Color("ffb280")],["spark",t("Efekt: Iskry","Effect: Sparks"),0,true,PURPLE],["orbit",t("Efekt: Orbity","Effect: Orbits"),90,true,PURPLE]]
	for i in items.size():
		var item: Array = items[i]
		var y := 210+i*155
		panel(ui,Rect2(44,y,632,133))
		label(ui,item[1],21,Vector2(70,y+12),Vector2(568,42),item[4],true,HORIZONTAL_ALIGNMENT_LEFT)
		if not item[3]: theme_preview(item[0],Rect2(70,y+58,308,52))
		var owned: bool = item[0] in Store.data["effects" if item[3] else "themes"]
		var selected: bool = Store.data["effect" if item[3] else "theme"] == item[0]
		var text := t("Aktywny ✓","Active ✓") if selected else (t("Wybierz","Select") if owned else str(item[2])+" ◈")
		button(ui,text,Rect2(410,y+68,240,50),func():
			if not Store.purchase(item[0],item[2],item[3]): toast(t("Za mało monet lub błąd zapisu","Not enough coins or save error"))
			shop(),false,selected)
	label(ui,"◈ "+str(int(Store.data.coins))+" NEON COINS",16,Vector2(44,974),Vector2(632,30),MUTED)
	button(ui,t("NEON PLUS  /  Galaxy + Nova","NEON PLUS  /  Galaxy + Nova"),Rect2(44,1010,632,76),premium_shop,true)
	button(ui,t("Motywy z gry • ION / TIDAL","Play rewards • ION / TIDAL"),Rect2(44,1100,632,58),earned_themes)
	button(ui,"PLASMA",Rect2(44,1175,305,54),lab).add_theme_font_size_override("font_size",18)
	button(ui,t("Motywy za kryształy","Crystal themes"),Rect2(371,1175,305,54),crystal_themes).add_theme_font_size_override("font_size",17)

func crystal_themes() -> void:
	change("crystal_themes")
	header(t("Kolekcja kryształów","Crystal collection"),t("Kryształy · %d","Crystals · %d") % int(Store.data.crystals))
	var index := 0
	for id in Catalog.PREMIUM_THEMES:
		var offer: Dictionary = Catalog.PREMIUM_THEMES[id]
		var y := 210+index*231
		var owned: bool = id in Store.data.themes
		var selected: bool = Store.data.theme==id
		panel(ui,Rect2(44,y,632,210))
		label(ui,offer.name[0 if Store.data.settings.language=="pl" else 1],26,Vector2(66,y+10),Vector2(588,49),Crystal.GOLD,true)
		theme_preview(id,Rect2(90,y+63,540,65))
		var caption := t("Aktywny ✓","Active ✓") if selected else t("Wybierz motyw","Use theme")
		if not owned: caption = t("Odbierz w sklepie","Available in the shop") if int(offer.price)==0 else "◆  "+str(int(offer.price))
		button(ui,caption,Rect2(124,y+140,472,54),func():
			if int(offer.price)==0 and not owned:
				premium_shop()
				return
			if Store.select_crystal_theme(id): crystal_themes()
			else: toast(t("Potrzebujesz więcej kryształów lub zapis się nie powiódł.","You need more crystals or your changes could not be saved.")),owned and not selected,selected)
		index += 1

func shop_tabs(selected: String) -> void:
	var tabs := [["themes",t("Motywy","Themes"),shop],["boosters",t("Pomocnicy","Boosters"),func(): boosters(false)],["premium","Premium",premium_shop]]
	for i in tabs.size():
		button(ui,tabs[i][1],Rect2(44+i*216,145,200,48),tabs[i][2],selected==tabs[i][0]).add_theme_font_size_override("font_size",18)

func premium_shop() -> void:
	var previous_scroll := 0
	if screen=="premium" and is_instance_valid(premium_scroll): previous_scroll = premium_scroll.scroll_vertical
	else: premium_seen=[]
	change("premium")
	notice.position=Vector2(44,1166);notice.size=Vector2(632,22)
	header(t("Sklep Crystal","Crystal shop"))
	shop_tabs("premium")
	var scroll:=ScrollContainer.new();scroll.position=Vector2(36,214);scroll.size=Vector2(648,880);ui.add_child(scroll)
	premium_scroll = scroll
	var content:=Control.new();content.custom_minimum_size=Vector2(630,2880);content.mouse_filter=Control.MOUSE_FILTER_IGNORE;scroll.add_child(content)
	scroll.set_deferred("scroll_vertical",previous_scroll)
	var spotlight: bool = Billing.available(Catalog.STARTER) or "sapphire" in Store.data.themes
	var cards := content
	if spotlight:
		catalog_card(content,Catalog.STARTER,0)
		cards = Control.new()
		cards.position.y = 222
		cards.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.add_child(cards)
	panel(cards,Rect2(0,0,630,524))
	ornament(cards,"crown",Rect2(27,30,254,233))
	label(cards,"NEON PLUS",29,Vector2(274,50),Vector2(330,48),Crystal.GOLD,true,HORIZONTAL_ALIGNMENT_LEFT)
	var board_preview=preload("res://scripts/theme_preview.gd").new();board_preview.theme_id="cyber_galaxy";board_preview.position=Vector2(263,109);board_preview.size=Vector2(337,90);cards.add_child(board_preview)
	var effect=preload("res://scripts/cosmetic_preview.gd").new();effect.position=Vector2(282,199);effect.size=Vector2(299,49);cards.add_child(effect)
	label(cards,t("Galaxy + Nova · jednorazowo, na stałe","Galaxy + Nova · one time, permanent"),20,Vector2(20,272),Vector2(590,43),PURPLE,true)
	label(cards,t("Wyłącza wszystkie reklamy automatyczne. Reklamy z nagrodą pozostają dobrowolne.","Removes all automatic ads. Rewarded ads stay optional."),19,Vector2(20,325),Vector2(590,72),WHITE).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	button(cards,t("Aktywuj Galaxy + Nova ✓","Activate Galaxy + Nova ✓") if Store.data.neon_plus else purchase_caption(Billing.PLUS),Rect2(20,408,590,70),func():
		if Store.data.neon_plus: Store.purchase("cyber_galaxy",-1);Store.purchase("nova",-1,true)
		else: parent_purchase(Billing.PLUS),true,not Store.data.neon_plus and not Billing.available(Billing.PLUS)).add_theme_font_size_override("font_size",20)
	panel(cards,Rect2(0,544,630,286))
	ornament(cards,"chest",Rect2(25,563,163,161))
	label(cards,t("PAKIET RATUNKOWY","RESCUE PACK"),26,Vector2(183,574),Vector2(407,48),Crystal.GOLD,true)
	label(cards,t("10 młotków + 20 zmian","10 hammers + 20 shuffles"),22,Vector2(185,631),Vector2(405,52),WHITE,true)
	label(cards,t("Przedmioty zużywalne","Consumable items"),17,Vector2(185,680),Vector2(405,44),MUTED)
	button(cards,purchase_caption(Billing.PACK),Rect2(20,742,590,66),func(): parent_purchase(Billing.PACK),true,not Billing.available(Billing.PACK)).add_theme_font_size_override("font_size",20)
	panel(cards,Rect2(0,850,630,650))
	var icon:=TextureRect.new();icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;icon.texture=preload("res://assets/ui/tactical.svg");icon.position=Vector2(22,872);icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;icon.size=Vector2(60,60);cards.add_child(icon)
	label(cards,t("PAKIET TAKTYCZNY","TACTICAL PACK"),26,Vector2(90,873),Vector2(510,52),WHITE,true)
	label(cards,t("5 obrotów + 3 cofnięcia","5 rotations + 3 undos"),25,Vector2(20,940),Vector2(590,52),CYAN,true)
	for i in 2:
		var preview=preload("res://scripts/booster_preview.gd").new();preview.kind="rotate" if i==0 else "undo";preview.position=Vector2(20,1000+i*130);preview.size=Vector2(590,100);cards.add_child(preview)
		label(cards,t("Obrót 90° · najpierw podgląd","Rotate 90° · preview first") if i==0 else t("Cofnięcie · plansza i wynik wracają","Undo · restore board and score"),17,Vector2(20,1094+i*130),Vector2(590,34),MUTED)
	if Billing.available(Billing.TACTICAL): button(cards,purchase_caption(Billing.TACTICAL),Rect2(20,1300,590,70),func(): parent_purchase(Billing.TACTICAL),true).add_theme_font_size_override("font_size",20)
	else: label(cards,t("Oferta Google Play jeszcze niedostępna","Google Play offer is not available yet"),19,Vector2(20,1300),Vector2(590,80),MUTED).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label(cards,t("Pakiet zużywalny · można kupić ponownie","Consumable pack · repeat purchases available"),17,Vector2(20,1410),Vector2(590,50),MUTED)
	var line_y := 1520
	if not spotlight:
		catalog_card(cards,Catalog.STARTER,line_y)
		line_y += 224
	var crystal_ids := ["crystals_500","crystals_1200","crystals_3500"]
	for index in crystal_ids.size():
		crystal_pack_tile(cards,crystal_ids[index],Rect2(index*213,line_y,203,278))
	line_y += 302
	catalog_card(cards,Catalog.SEASONAL,line_y)
	content.custom_minimum_size.y = line_y+224+int(cards.position.y)
	premium_status=label(ui,billing_status(),16,Vector2(44,1116),Vector2(632,48),MUTED);premium_status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	button(ui,t("Odśwież oferty","Refresh offers"),Rect2(44,1194,290,54),Billing.refresh_catalog,false,Billing.native==null).add_theme_font_size_override("font_size",17)
	button(ui,t("Przywróć zakupy","Restore purchases"),Rect2(354,1194,322,54),Billing.restore,false,Billing.native==null).add_theme_font_size_override("font_size",17)
	for id in Catalog.PRODUCTS:
		if Billing.available(id) and not id in premium_seen:
			premium_seen.append(id)
			Store.purchase_metric(id,"views")
			Analytics.record("product_view",{"product":id})
	Store.save()

func crystal_pack_tile(parent: Control, id: String, rect: Rect2) -> void:
	var offer: Dictionary = Catalog.PRODUCTS[id]
	var language := 0 if Store.data.settings.language=="pl" else 1
	var tile := panel(parent,rect)
	ornament(tile,id,Rect2(10,8,183,149))
	label(tile,offer.name[language],18,Vector2(8,157),Vector2(187,37),Crystal.GOLD,true)
	var available := Billing.available(id)
	var caption := purchase_caption(id) if available else t("Niedostępny","Unavailable")
	var checkout := button(tile,caption,Rect2(10,205,183,55),func(): parent_purchase(id),true,not available)
	checkout.add_theme_font_size_override("font_size",16)
	checkout.tooltip_text = offer.detail[language]

func catalog_card(parent: Control, id: String, y: int) -> void:
	var offer: Dictionary = Catalog.PRODUCTS[id]
	var language := 0 if Store.data.settings.language=="pl" else 1
	var owned: bool = offer.has("themes") and offer.themes[0] in Store.data.themes
	panel(parent,Rect2(0,y,630,204))
	ornament(parent,id,Rect2(13,y+9,174,183))
	label(parent,offer.name[language],24,Vector2(184,y+20),Vector2(424,45),Crystal.GOLD,true)
	label(parent,offer.detail[language],16,Vector2(184,y+65),Vector2(424,43),MUTED)
	if owned:
		button(parent,t("Przejdź do kolekcji","Open collection"),Rect2(194,y+119,412,60),crystal_themes)
	elif Billing.available(id):
		button(parent,purchase_caption(id),Rect2(194,y+119,412,60),func(): parent_purchase(id),true)
	else:
		label(parent,t("Oferta Google Play niedostępna","Google Play offer unavailable"),18,Vector2(184,y+116),Vector2(424,61),MUTED)

func purchase_caption(product: String) -> String:
	if Billing.busy: return t("Trwa obsługa zakupu…","Processing purchase…")
	var price: String = Billing.price(product)
	if price.is_empty(): return t("Zakup obecnie niedostępny","Purchase currently unavailable")
	return t("Kup za ","Buy for ")+price

func billing_status() -> String:
	if Billing.pending: return t("Płatność oczekuje na potwierdzenie Google Play.","Payment is pending Google Play confirmation.")
	if OS.get_name()!="Android": return t("Zakupy są dostępne w wersji Android z Google Play.","Purchases are available in the Android version from Google Play.")
	if Billing.state=="configuration_required": return t("Zakupy nie zostały jeszcze uruchomione.","Purchases have not been activated yet.")
	if Billing.products.is_empty(): return t("Nie udało się pobrać ofert. Sprawdź internet i spróbuj ponownie.","Offers could not load. Check your connection and try again.")
	return t("Ceny i płatność obsługuje Google Play.","Prices and payment are handled by Google Play.")

func parent_purchase(product: String) -> void:
	if not Billing.available(product): return
	Store.purchase_metric(product,"opened");Store.save()
	change("parent_gate")
	header(t("Dostęp dla rodzica","Parent access"))
	label(ui,t("Ten ekran jest dla rodzica lub opiekuna.","This screen is for a parent or guardian."),24,Vector2(60,248),Vector2(600,90),WHITE,true).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label(ui,t("Po potwierdzeniu otworzy się płatność Google Play. Możesz ją anulować.","After confirmation, Google Play payment will open. You can cancel it."),21,Vector2(60,365),Vector2(600,100),MUTED).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var gate = preload("res://scripts/parent_gate.gd").new()
	label(ui,"%d × %d = ?" % [gate.left,gate.right],40,Vector2(60,500),Vector2(600,80),CYAN,true)
	var answer := LineEdit.new()
	answer.position = Vector2(180,615)
	answer.size = Vector2(360,78)
	answer.max_length = 5
	answer.placeholder_text = t("Wpisz wynik","Enter the answer")
	answer.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
	answer.add_theme_font_size_override("font_size",25)
	ui.add_child(answer)
	var confirm := func():
		if Billing.purchase(product,gate,answer.text):
			premium_shop()
		else:
			premium_shop()
			toast(t("Nie potwierdzono dostępu. Spróbuj ponownie.","Access not confirmed. Please try again."))
	button(ui,t("Przejdź do płatności — ","Continue to payment — ")+Billing.price(product),Rect2(44,775,632,80),confirm,true).add_theme_font_size_override("font_size",20)
	answer.text_submitted.connect(func(_text): confirm.call())
	button(ui,t("Anuluj i wróć do sklepu","Cancel and return to shop"),Rect2(44,885,632,76),premium_shop)

func _billing_changed() -> void:
	if screen=="premium": premium_shop()
	elif screen=="tactical": tactical_panel(booster_focus)

func _billing_message(code: String) -> void:
	var texts := {
		"delivered":["Zakup zapisany. Dziękujemy!","Purchase saved. Thank you!"],
		"restored":["Sprawdzono zakupy konta Google Play.","Google Play account purchases checked."],
		"pending":["Płatność oczekuje. Nagroda pojawi się po potwierdzeniu.","Payment pending. Items arrive after confirmation."],
		"cancelled":["Zakup anulowany.","Purchase cancelled."],
		"save_failed":["Nie zapisano zakupu. Nie usuwaj danych gry; spróbuj przywrócić zakup.","Purchase could not be saved. Keep game data and try restoring."],
		"verification_failed":["Nie udało się potwierdzić zakupu.","Purchase verification failed."],
		"settlement_pending":["Zakup zapisany. Potwierdzenie Google Play zostanie ponowione.","Purchase saved. Google Play confirmation will retry."]}
	if screen=="premium": premium_shop()
	var text: Array = texts.get(code,["Zakup niedostępny. Spróbuj ponownie w Google Play.","Purchase unavailable. Please try again in Google Play."])
	call_deferred("toast",t(text[0],text[1]))

func settings() -> void:
	change("settings")
	header(t("Ustawienia","Settings"))
	var keys := ["sound","music","vibration"]
	var names := [t("Efekty dźwiękowe","Sound effects"),t("Muzyka","Music"),t("Wibracje","Vibration")]
	for i in 3:
		var key: String = keys[i]
		button(ui,names[i]+": "+(t("WŁ.","ON") if Store.data.settings[key] else t("WYŁ.","OFF")),Rect2(44,230+i*123,632,92),func():
			Store.data.settings[key] = not Store.data.settings[key]
			Store.save()
			Sound.apply()
			settings())
	button(ui,"Język / Language: "+Store.data.settings.language.to_upper(),Rect2(44,638,632,92),func():
		Store.data.settings.language = "en" if Store.data.settings.language=="pl" else "pl"
		Store.save()
		settings())
	var reduced: bool = Store.data.settings.get("reduced_motion",false)
	button(ui,t("Ograniczone animacje","Reduce motion")+"  ·  "+(t("WŁ.","ON") if reduced else t("WYŁ.","OFF")),Rect2(44,775,632,72),func():
		Store.data.settings.reduced_motion = not reduced
		Store.save()
		background.motion = reduced
		settings())
	button(ui,t("Informacje i prywatność","About & privacy"),Rect2(44,872,632,71),info)
	button(ui,t("Diagnostyka testera","Tester diagnostics"),Rect2(44,968,632,67),tester_screen)
	privacy_button = button(ui,t("Ustawienia prywatności reklam","Ad privacy options"),Rect2(44,1132,632,64),Ads.privacy)
	privacy_button.visible = Ads.privacy_required()

	label(ui,"CRYSTAL EDITION  /  "+str(ProjectSettings.get_setting("application/config/version")),16,Vector2(44,1070),Vector2(632,45),MUTED)

func info() -> void:
	change("info")
	header(t("Jak grać i informacje","How to play & about"))
	var privacy_url: String = AppConfig.data.get("privacy_url","")
	if privacy_url.begins_with("https://"):
		button(ui,t("Polityka prywatności online ↗","Privacy policy online ↗"),Rect2(44,140,632,50),func(): OS.shell_open(privacy_url))
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(44,200)
	scroll.size = Vector2(632,850)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	ui.add_child(scroll)
	var content := Label.new()
	content.custom_minimum_size.x = 604
	content.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_theme_font_override("font",regular)
	content.add_theme_font_size_override("font_size",21)
	content.add_theme_color_override("font_color",WHITE)
	content.text = t("KAMPANIA\n\nPrzycisk Graj uruchamia kolejny poziom lub wznawia zapis. Osiągnij pokazane cele w limicie ruchów. Nowa próba jest zawsze bezpłatna. Raz na próbę możesz dobrowolnie obejrzeć gotową reklamę za pokazany wcześniej ratunek. Poziom 10 odblokowuje ION. Pięć różnych ukończonych dni Daily odblokowuje TIDAL; przerwy nie kasują pieczątek.\n\nJAK GRAĆ\n\nPrzeciągnij jedną z trzech figur na planszę 8 × 8. Figura unosi się nad palcem, aby podgląd był widoczny. Zielony podgląd oznacza poprawne miejsce, czerwony — kolizję. Nie można obracać figur.\n\nWypełnij cały rząd lub kolumnę, aby zwolnić miejsce. Pełne linie znikają jednocześnie. Nowe trzy figury otrzymasz po wykorzystaniu całej ręki. Gra kończy się, gdy żadna figura nie pasuje.\n\nPUNKTY I COMBO\n\n10 punktów za kwadrat, 100 za linię, 75 za każdą dodatkową linię w ruchu. Kolejne ruchy z kasowaniem linii dodają combo: +50 za każdy poziom powyżej pierwszego. Ruch bez linii zeruje combo.\n\nTIME ATTACK\n\n180 sekund aktywnej gry. Co najmniej dwie linie w jednym ruchu dodają po 3 sekundy za linię, maksymalnie 15. Pauza i tło zatrzymują zegar.\n\nNEON COINS\n\n15 monet za pierwszy start dnia, 10 za nowy rekord po grze, 80 za pierwsze ukończenie wyzwania dnia oraz pakiet pomocników za dobrowolną reklamę z nagrodą. Monety nie mają wartości pieniężnej.\n\nPRYWATNOŚĆ\n\nPostęp i ustawienia zapisują się wyłącznie lokalnie. Nie wymagamy konta, lokalizacji, kontaktów ani serwera. Usunięcie danych aplikacji usuwa zapis. Reklamy, jeśli SDK jest dostępne, obsługuje Google AdMob; zgody obsługuje Google UMP. Preferencje zgód zmienisz w Ustawieniach. Brak internetu nie blokuje gry.\n\nZakupy opcjonalne obsługuje Google Play. Neon Plus wyłącza reklamy automatyczne i odblokowuje Galaxy + Nova. Płatny pakiet daje 10 Młotków i 20 Zmian. Polityka HTML, licencje i instrukcje publikacji znajdują się w źródłach projektu.\n\n© 2026 Neon Block Master\nOryginalne grafiki i syntezowane audio.\nGodot Engine — MIT. DejaVu Fonts — licencja Bitstream Vera / Arev. Integracja AdMob — Poing Studios (MIT).",
	"CAMPAIGN\n\nPlay starts the next level or resumes your save. Reach the shown goals within the move limit. Retrying is always free. Once per attempt, a ready optional ad can grant the rescue previewed on the board. Level 10 unlocks ION. Five different Daily completion dates unlock TIDAL; missed days keep your stamps.\n\nHOW TO PLAY\n\nDrag one of three blocks onto the 8 × 8 board. The block floats above your finger so you can see its preview. Green means a valid placement; red means a collision. Blocks cannot be rotated.\n\nFill an entire row or column to free space. All full lines clear simultaneously. Use all three blocks to get a fresh hand. The game ends when no remaining block fits.\n\nSCORE & COMBO\n\n10 points per square, 100 per line, and 75 per additional line in the same move. Consecutive line-clearing moves build a combo: +50 per level above the first. A move without a clear resets the combo.\n\nTIME ATTACK\n\n180 seconds of active play. Clear at least two lines in one move to gain 3 seconds per line, capped at 15. Pausing or backgrounding stops the clock.\n\nNEON COINS\n\n15 coins for the first launch each day, 10 for a new personal best at game end, 80 for the first daily completion with an optional rewarded-ad rescue pack. Coins have no cash value.\n\nPRIVACY\n\nProgress and settings stay on your device. No accounts, location, contacts or game servers are required. Clearing app data removes progress. Where the ad SDK is available, Google AdMob handles ads and Google UMP handles consent. Manage consent in Settings. Offline play always works.\n\nOptional purchases use Google Play. Neon Plus removes automatic ads and unlocks Galaxy + Nova. A paid pack grants 10 Hammers and 20 Shuffles. The HTML policy, licenses and publishing instructions are included in the project source.\n\n© 2026 Neon Block Master\nOriginal art and synthesized audio.\nGodot Engine — MIT. DejaVu Fonts — Bitstream Vera / Arev license. AdMob integration — Poing Studios (MIT).")
	content.text += t("\n\nNEON LAB\nMotyw PLASMA: 240 monet lub trzy dobrowolne reklamy z nagrodą. Postęp nie wygasa. Po rozgrywce możesz obejrzeć reklamę, aby raz podwoić zdobyte w niej monety. Nowe POMOCNIKI: Młotek usuwa obszar 3×3, a Zmiana wymienia zestaw klocków. Jedna dobrowolna reklama daje 1 Młotek i 2 Zmiany; ten sam pakiet kupisz za 90 monet. Pakiet startowy jest gratis. Pomocniki są wyłączone w Daily.","\n\nNEON LAB\nPLASMA theme: 240 coins or three optional rewarded ads. Progress never expires. After a run, you can watch an ad to double the coins earned in that run once. BOOSTERS: Hammer clears a 3×3 area, Shuffle replaces your hand. One optional rewarded ad gives 1 Hammer and 2 Shuffles; the same pack costs 90 coins. A starter pack is free. Boosters are disabled in Daily.")
	if AppConfig.production():
		content.text = content.text.replace("Ta wersja używa identyfikatorów reklam testowych.","Ta wersja korzysta z Google AdMob.").replace("This build uses test ad IDs","This build uses Google AdMob")
	if not AppConfig.advertising_enabled():
		content.text = content.text.split("NEON COINS")[0]+t("NEON COINS\n\nMonety zdobędziesz za codzienne uruchomienie, rekordy i wyzwania. Motywy są kosmetyczne i nie zmieniają zasad.\n\nPRYWATNOŚĆ\n\nTa wersja działa bez reklam i bez modułu reklamowego Google. Nie ma własnych kont ani serwera gry. Opcjonalne płatności obsługuje Google Play. Nie pytamy o wiek. Wyniki, monety, motywy i ustawienia są zapisywane wyłącznie na urządzeniu. Czyszczenie danych aplikacji usuwa zapis. Nie mamy dostępu do kontaktów, zdjęć ani lokalizacji GPS.\n\nDLA DZIECI I DOROSŁYCH\n\nGra jest przeznaczona dla różnych grup wiekowych. Ocena treści w sklepie zostanie ustalona na podstawie ankiety IARC.\n\nWYDAWCA\n","NEON COINS\n\nEarn coins through daily visits, records and challenges. Themes are cosmetic and do not change the rules.\n\nPRIVACY\n\nThis version has no ads or Google advertising module. There are no game accounts or servers. Optional payments are handled by Google Play. We do not ask your age. Scores, coins, themes and settings stay on your device. Clearing app data removes your save. We do not access contacts, photos or GPS location.\n\nCHILDREN AND ADULTS\n\nThe game is intended for different age groups. The store content rating will be determined through the IARC questionnaire.\n\nPUBLISHER\n")+AppConfig.data.get("publisher_name","")+"\n"+AppConfig.data.get("contact_email","")
	if AppConfig.advertising_enabled():
		content.text = content.text.split("PRYWATNOŚĆ")[0] if Store.data.settings.language=="pl" else content.text.split("PRIVACY")[0]
		content.text += t("\nPRYWATNOŚĆ\n\nReklamy Google AdMob używają ograniczonego profilu dla dzieci dla wszystkich graczy: child-directed, under-age, limit treści G i żądania niepersonalizowane. Nie pytamy o datę urodzenia ani nie przyznajemy korzyści za deklarację starszego wieku. SDK może przetwarzać dane techniczne, np. IP i diagnostykę; nie obiecujemy braku danych po stronie dostawcy. Wyniki i monety pozostają lokalnie.\n\n","\nPRIVACY\n\nGoogle AdMob ads use the restricted child-directed, under-age, G-rated, non-personalised request profile for all players. We do not ask your birth date or reward an older age declaration. The provider may process technical information such as IP and diagnostics; this is not a zero-data claim. Scores and coins remain local.\n\n")
		content.text += t("Tryb: reklamy produkcyjne.\n","Mode: production ads.\n") if AppConfig.production() else t("Tryb: oficjalne reklamy testowe Google, bez przychodu.\n","Mode: official Google test ads, no revenue.\n")
		content.text += AppConfig.data.get("publisher_name","")+"\n"+AppConfig.data.get("contact_email","")
	scroll.add_child(content)
	button(ui,t("Zagrajmy","Let's play"),Rect2(44,1080,306,80),play_campaign,true)
	button(ui,t("Licencje","Licenses"),Rect2(370,1080,306,80),licenses)

func toast(text: String) -> void:
	if screen=="game" and is_instance_valid(game_instruction): game_instruction.hide()
	notice.text = text
	toast_time = 3.2

func _ads_changed() -> void:
	if screen=="settings" and is_instance_valid(privacy_button): privacy_button.visible = Ads.privacy_required()
	if screen == "shop": shop()
	elif screen == "result": result_screen()
	elif screen == "lab": lab()
	elif screen == "boosters": boosters(boost_return_game)
	elif screen == "campaign_rescue": update_campaign_reward_button()
	elif screen=="daily": update_daily_double_button()
	elif screen=="progress" and is_instance_valid(ad_chest_button):
		ad_chest_button.disabled = not Store.rewarded_chest_available(Store.today()) or not Ads.reward_available()
	elif screen=="tactical" and not Ads.fullscreen: tactical_panel(booster_focus)

func back() -> void:
	if Ads.fullscreen or transition_pending: return
	if screen in ["campaign_rescue","campaign_result"]:
		if screen=="campaign_result" and not commit_campaign_result(): return
		menu()
		return
	if screen in ["tactical","rotate_preview"]:
		return_booster_board()
		return
	if rotate_selecting:
		game_screen()
		return
	if hammer_aim:
		select_hammer()
		return
	if screen=="rescue":
		finish()
		return
	if not overlay.get_children().is_empty() and screen != "pause": clear_nodes(overlay)
	elif screen == "game": pause_game()
	elif screen == "pause": game_screen()
	elif screen == "menu":
		modal(t("Zakończyć grę?","Exit game?"),t("Postęp jest zapisany.","Your progress is saved."),[[t("Zakończ","Exit"),func(): get_tree().quit()],[t("Zostań","Stay"),func(): clear_nodes(overlay)]])
	elif screen == "lab": shop()
	elif screen in ["premium","parent_gate"]: shop()
	elif screen == "shop": leave_shop()
	elif screen == "crystal_themes": shop()
	elif screen == "season": progress_screen()
	elif screen == "boosters" and boost_return_game: game_screen()
	else: menu()

func _notification(what: int) -> void:
	if not is_instance_valid(stage): return
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		app_active=false
		if screen == "game": pause_game()
		else: Store.save()
	elif what==NOTIFICATION_APPLICATION_RESUMED or what==NOTIFICATION_APPLICATION_FOCUS_IN:
		app_active=true
		if resume_transition_on_focus and screen=="pause":
			resume_transition_on_focus=false
			game_screen()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST: back()
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		if model != null: checkpoint()
		get_tree().quit()

func licenses() -> void:
	change("licenses")
	header(t("Licencje","Licenses"))
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(44,190)
	scroll.size = Vector2(632,960)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	ui.add_child(scroll)
	var text := Label.new()
	text.custom_minimum_size.x = 600
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_theme_font_override("font",regular)
	text.add_theme_font_size_override("font_size",17)
	text.text = "Neon Block Master — MIT\nCopyright (c) 2026 Neon Block Master contributors\n\nPoing Studios AdMob — MIT\nCopyright (c) 2023–2026 Poing Studios\n\n"
	for path in ["res://assets/GODOT-LICENSE.txt","res://assets/FONT-LICENSE.txt","res://assets/GODOT-COPYRIGHT.txt"]:
		text.text += FileAccess.get_file_as_string(path)+"\n\n"
	scroll.add_child(text)

func double_reward() -> void:
	var bonus: Dictionary = Store.data.result_bonus
	if bonus.is_empty() or bonus.claimed: return
	var id: String = bonus.id
	Ads.reward(func():
		if Store.claim_result_bonus(id):
			if screen == "result": result_screen()
			toast(t("Nagroda podwojona!","Reward doubled!")),"result_double")

func lab() -> void:
	change("lab")
	header("NEON LAB",t("Twój nowy motyw. Twój wybór.","Your next theme. Your choice."))
	panel(ui,Rect2(44,220,632,340))
	label(ui,"P L A S M A",38,Vector2(70,245),Vector2(580,70),Color("ffe176"),true)
	var colors: Array = View.PALETTES.plasma
	for i in 5:
		var p := panel(ui,Rect2(98+i*108,355,92,92))
		p.add_theme_stylebox_override("panel",style(colors[i].darkened(.65),colors[i],18))
	label(ui,t("Kosmetyczny motyw • te same zasady gry","Cosmetic theme • same rules of play"),17,Vector2(60,480),Vector2(600,50),MUTED)
	var owned: bool = "plasma" in Store.data.themes
	if not AppConfig.advertising_enabled():
		label(ui,t("PLASMA ODBLOKOWANA ✓","PLASMA UNLOCKED ✓") if owned else "240 NEON COINS",28,Vector2(44,620),Vector2(632,60),CYAN,true)
		label(ui,t("Monety zdobywasz grając: za wyzwania i rekordy.","Earn coins by playing challenges and setting records."),18,Vector2(44,720),Vector2(632,50),WHITE)
		button(ui,t("Wybierz motyw","Select theme") if owned else t("Odblokuj za 240 monet","Unlock for 240 coins"),Rect2(44,850,632,85),func():
			if Store.purchase("plasma",240): lab()
			else: toast(t("Za mało monet lub błąd zapisu","Not enough coins or a save error")),true,not owned and Store.data.coins<240)
		label(ui,t("Bez reklam. Bez losowych nagród.","No ads. No random rewards."),18,Vector2(44,990),Vector2(632,50),MUTED)
		return
	var charges := int(Store.data.lab_charges)
	label(ui,t("PLASMA ODBLOKOWANA ✓","PLASMA UNLOCKED ✓") if owned else t("ŁADUNKI NEONU  %d / 3","NEON CHARGES  %d / 3") % charges,25,Vector2(44,600),Vector2(632,50),CYAN,true)
	for i in 3:
		var p := panel(ui,Rect2(78+i*194,674,176,22))
		p.add_theme_stylebox_override("panel",style(CYAN if i<charges or owned else Color("17243d"),CYAN if i<charges or owned else Color("30415c"),11))
	label(ui,t("1 obejrzana reklama = 1 ładunek. Bez losowania.","1 rewarded ad = 1 charge. No random rewards."),18,Vector2(44,720),Vector2(632,48),WHITE)
	label(ui,t("Postęp nie wygasa. Możesz wrócić w dowolnej chwili.","Progress never expires. Come back whenever you like."),16,Vector2(44,768),Vector2(632,42),MUTED)
	button(ui,t("Reklama: +1 ładunek do PLASMA","Watch ad: +1 PLASMA charge"),Rect2(44,852,632,82),lab_reward,true,owned or not Ads.reward_available())
	button(ui,t("Wybierz odblokowany motyw","Select unlocked theme") if owned else t("Albo odblokuj za 240 Neon Coins","Or unlock for 240 Neon Coins"),Rect2(44,956,632,82),func():
		if Store.purchase("plasma",240): lab()
		else: toast(t("Za mało monet lub błąd zapisu","Not enough coins or a save error")),false,not owned and Store.data.coins<240)
	label(ui,t("Monety zdobędziesz też grając, bez reklam.","You can also earn coins by playing without ads."),18,Vector2(44,1064),Vector2(632,44),MUTED)
	if not owned and not Ads.reward_available():
		label(ui,t("Brak reklamy lub trwa przerwa między reklamami.","No ad available, or ad cooldown in progress."),16,Vector2(44,1120),Vector2(632,44),MUTED)

func lab_reward() -> void:
	if "plasma" in Store.data.themes: return
	Ads.reward(func():
		if Store.add_plasma_charge():
			if screen == "lab": lab()
			toast(t("PLASMA odblokowana!","PLASMA unlocked!") if "plasma" in Store.data.themes else t("+1 ładunek neonu","+1 neon charge")),"plasma")

func launch_menu() -> void:
	if AppConfig.age_choice_required():
		age_screen()
		return
	var reward := Store.login_reward()
	menu()
	if reward > 0: toast(t("Codzienny bonus: +15 Neon Coins","Daily bonus: +15 Neon Coins"))

func age_screen() -> void:
	# Only used by a future advertising-enabled package. The ad-free family
	# package skips this screen and does not collect unnecessary age information.
	change("age")
	label(ui,t("Twoja grupa wiekowa","Your age group"),32,Vector2(44,170),Vector2(632,60),WHITE,true)
	label(ui,t("Wybierz swój przedział wiekowy.","Choose your age group."),20,Vector2(44,270),Vector2(632,55),MUTED)
	var bands := ["under_13","13_15","16_17","18_plus","unknown"]
	var labels := [t("Poniżej 13 lat","Under 13"),"13–15","16–17",t("18 lat lub więcej","18 or older"),t("Nie chcę podawać","Prefer not to say")]
	for i in bands.size():
		var band: String = bands[i]
		var choice := button(ui,labels[i],Rect2(70,390+i*125,580,85),func():
			Store.set_age_band(band)
			Ads.start_if_allowed()
			launch_menu())
		choice.add_theme_stylebox_override("normal",style(Color("17243f"),Color("536080"),24))

func ad_status() -> void:
	change("ad_status")
	header(t("Reklamy — status","Ads — status"))
	notice.position = Vector2(44,145)
	notice.size = Vector2(632,60)
	ad_state_label = label(ui,Ads.automatic_status_text()+"\n\nZ nagrodą / Rewarded: "+Ads.status_text(),17,Vector2(44,195),Vector2(632,260),CYAN)
	ad_state_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(44,475)
	scroll.size = Vector2(632,475)
	ui.add_child(scroll)
	var details := Label.new()
	details.custom_minimum_size = Vector2(600,0)
	details.add_theme_font_override("font",regular)
	details.add_theme_font_size_override("font_size",17)
	details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details.text = Ads.details_text()
	ad_detail_label = details
	scroll.add_child(details)
	button(ui,t("Ponów pobieranie","Retry loading"),Rect2(44,990,632,76),func(): Ads.retry(); ad_status())
	button(ui,t("Pakiet ratunkowy →","Rescue pack →"),Rect2(44,1090,632,76),func(): boosters(false),true)
	button(ui,t("Kopiuj szczegóły","Copy details"),Rect2(44,1185,632,54),func():
		DisplayServer.clipboard_set(Ads.details_text())
		toast(t("Skopiowano szczegóły reklamy.","Ad details copied."))).add_theme_font_size_override("font_size",17)

func hammer_count() -> int:
	if failure_hammer_mode: return int(Store.data.boosts.hammer) if failure_hammer_from_stock else int(model.campaign.get("bonus_hammer",0))
	return int(model.campaign.get("bonus_hammer",0)) if model.mode=="campaign" and int(model.campaign.get("bonus_hammer",0))>0 else int(Store.data.boosts.hammer)

func select_hammer() -> void:
	if screen!="game" or model.mode=="daily" or hammer_count()<1: return
	cancel_drag()
	hammer_aim = not hammer_aim
	if not hammer_aim and failure_hammer_mode:
		campaign_rescue_screen()
		return
	if is_instance_valid(hammer_button):
		hammer_button.text = (t("Anuluj","Cancel") if hammer_aim else t("Młotek ×%d","Hammer ×%d") % hammer_count()) if model.mode=="campaign" else ("×" if hammer_aim else "×"+str(hammer_count()))
	if is_instance_valid(game_instruction):
		game_instruction.text = t("MŁOTEK: WSKAŻ OBSZAR 3×3 NA PLANSZY","HAMMER: CHOOSE A 3×3 AREA ON THE BOARD") if hammer_aim else t("PRZECIĄGNIJ FIGURĘ NA PLANSZĘ","DRAG A BLOCK ONTO THE BOARD")
		game_instruction.visible = hammer_aim or not Store.data.tutorial_done
	if hammer_aim and model.mode=="campaign" and not model.campaign.get("hammer_hint_seen",false):
		model.campaign.hammer_hint_seen = true
		checkpoint()
		game_instruction.text = t("Wskaż środek obszaru 3×3. Młotek usunie klocki i oznaczone pola.","Choose the centre of a 3×3 area. Clear blocks and marked cells.")
	view.hammer_preview = Vector2i(-1,-1)
	view.queue_redraw()
	notice.text = ""
	toast_time = 0

func use_hammer(cell: Vector2i) -> void:
	if not hammer_aim: return
	if screen!="game" or model.mode=="daily" or hammer_count()<1: return
	if model.mode=="campaign":
		checkpoint()
		if not Store.save_ok:
			toast(t("Nie zapisano gry. Młotek nie został zużyty.","Game not saved. Hammer was not spent."))
			return
		var cleared: Array = Store.recover_campaign_hammer(model.campaign.attempt,cell,failure_hammer_from_stock) if failure_hammer_mode else (Store.use_campaign_hammer(model.campaign.attempt,cell) if int(model.campaign.get("bonus_hammer",0))>0 else Store.use_owned_campaign_hammer(model.campaign.attempt,cell))
		if cleared.is_empty():
			toast(t("Wybierz zajęty obszar. Młotek nie został zużyty.","Choose an occupied area. Hammer was not spent.") if Store.save_ok else t("Nie zapisano użycia młotka. Spróbuj ponownie.","Hammer use was not saved. Please retry."))
			return
		model = Board.restore(Store.data.campaign.session)
		failure_hammer_mode=false
		Store.first_move(run_key())
		checkpoint()
		game_screen()
		view.burst(cleared)
		Sound.play("clear")
		if Campaign.won(model): campaign_win()
		return
	var before := model.snapshot()
	var cleared := model.hammer(cell)
	if cleared.is_empty():
		toast(t("Wybierz obszar z klockami — nie zużyto Młotka.","Pick an occupied area — no Hammer spent."))
		return
	if not model.has_moves(): model.deal()
	if not Store.spend_boost("hammer",model.snapshot()):
		model = Board.restore(before)
		view.model = model
		toast(t("Nie udało się zapisać. Młotek nie został zużyty.","Save failed. Hammer was not spent."))
		return
	Store.first_move(run_key())
	checkpoint()
	game_screen()
	view.burst(cleared)
	Sound.play("clear")
	toast(t("Młotek: usunięto %d pól!","Hammer: cleared %d cells!") % cleared.size())

func use_shuffle() -> void:
	if screen!="game" or model.mode in ["daily","campaign"] or Store.data.boosts.shuffle<1: return
	var before := model.snapshot()
	if not model.shuffle_hand(): return
	if not Store.spend_boost("shuffle",model.snapshot()):
		model = Board.restore(before)
		view.model = model
		toast(t("Błąd zapisu — Zmiana nie została zużyta.","Save failed — Shuffle was not spent."))
		return
	game_screen()
	Sound.play("place")
	toast(t("Nowy zestaw klocków. Plansza zostaje!","Fresh blocks. Your board stays!"))

func boosters(in_game := false) -> void:
	if in_game and model!=null: open_tactical();return
	boost_return_game=false
	change("boosters")
	notice.position=Vector2(36,198);notice.size=Vector2(648,26)
	header(t("Pomocnicy · plecak","Boosters · inventory"))
	shop_tabs("boosters")
	for i in BoosterRules.TYPES.size():
		var kind: String=BoosterRules.TYPES[i];var x:=36+(i%2)*336;var y:=230+(i/2)*214
		panel(ui,Rect2(x,y,312,194))
		var icon:=TextureRect.new();icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;icon.texture=load("res://assets/ui/"+kind+".svg");icon.position=Vector2(x+20,y+18);icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;icon.size=Vector2(58,58);icon.mouse_filter=Control.MOUSE_FILTER_IGNORE;ui.add_child(icon)
		label(ui,"×"+str(Store.booster_count(kind)),34,Vector2(x+100,y+18),Vector2(188,58),WHITE,true)
		label(ui,booster_name(kind),23,Vector2(x+20,y+100),Vector2(272,48),CYAN,true)
	label(ui,t("1 obrót na pierwszą próbę · tylko raz na zapis.
Doładowania za reklamę wybierasz dobrowolnie na planszy.","One trial rotation · once per save.
Choose optional ad refills from the board."),18,Vector2(36,680),Vector2(648,100),MUTED).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	button(ui,t("1 Młotek + 2 Zmiany · 90 monet","1 Hammer + 2 Shuffles · 90 coins"),Rect2(36,810,648,72),func():
		if Store.buy_rescue_pack(): boosters(false)
		else: toast(t("Potrzebujesz 90 monet i miejsca w plecaku.","You need 90 coins and inventory space.")),false,Store.data.coins<90 or not Store.can_add_rescue_pack()).add_theme_font_size_override("font_size",20)
	button(ui,t("Sklep · Neon Plus i pakiety","Shop · Neon Plus and packs"),Rect2(36,924,648,76),premium_shop,true).add_theme_font_size_override("font_size",21)
	button(ui,t("Wróć do planszy","Back to board") if model!=null else t("Graj","Play"),Rect2(36,1050,648,76),func():
		if model!=null: return_booster_board()
		else: play_campaign(),true)
	label(ui,"◈ "+str(int(Store.data.coins))+" NEON COINS",19,Vector2(36,1170),Vector2(648,45),CYAN)

func update_rescue_ad_button() -> void:
	if not Store.can_add_rescue_pack():
		rescue_ad_button.text = t("Plecak jest pełny","Inventory is full")
		rescue_ad_button.disabled = true
	elif Ads.reward_available():
		rescue_ad_button.text = t("Obejrzyj reklamę — odbierz pakiet","Watch an ad — get the pack")
		rescue_ad_button.disabled = false
	elif Ads.reward_cooldown_seconds()>0:
		rescue_ad_button.text = t("Kolejna reklama za %d s","Next ad in %d s") % Ads.reward_cooldown_seconds()
		rescue_ad_button.disabled = true
	elif Ads.reward_is_loading():
		rescue_ad_button.text = t("Ładowanie reklamy…","Loading an ad…")
		rescue_ad_button.disabled = true
	else:
		rescue_ad_button.text = t("Ponów pobieranie reklamy","Retry loading an ad")
		rescue_ad_button.disabled = false

func reward_rescue_pack() -> void:
	if not Store.can_add_rescue_pack(): return
	if not Ads.reward_available():
		Ads.retry()
		toast(t("Stan ładowania jest pod nagrodą.","Loading status is shown below the pack."))
		return
	var receipt := Crypto.new().generate_random_bytes(16).hex_encode()
	Ads.reward(func():
		if Store.grant_rescue_pack(receipt):
			if screen=="boosters": boosters(boost_return_game)
			toast(t("Nagroda: +1 Młotek i +2 Zmiany!","Reward: +1 Hammer and +2 Shuffles!"))
		else: toast(t("Nie udało się zapisać nagrody. Sprawdź miejsce w pamięci.","Could not save reward. Check available storage.")),"pack")

func no_moves() -> void:
	if model.mode=="campaign":
		campaign_failure()
		return
	if model.mode=="daily" or (model.mode=="time" and model.remaining<=0):
		finish()
		return
	cancel_drag()
	checkpoint()
	screen = "rescue"
	var actions: Array = [[t("Zagraj ponownie za darmo","Play again for free"),func(): result_next(model.mode)]]
	if model.can_undo(): actions.append([t("Cofnij ruch · Boostery","Undo move · Boosters"),func(): open_tactical("undo")])
	if Store.data.boosts.hammer>0:
		actions.append([t("Użyj Młotka 3×3","Use a 3×3 Hammer"),func(): game_screen(); select_hammer()])
	if Store.data.boosts.shuffle>0:
		actions.append([t("Zmień zestaw klocków","Shuffle your blocks"),func(): game_screen(); use_shuffle()])
	if not model.revived and AppConfig.advertising_enabled():
		actions.append([t("Reklama: kontynuuj tę partię","Ad: continue this run"),revive_with_ad,not Ads.reward_available()])
	actions.append([t("Zakończ rozgrywkę","Finish this run"),func(): finish()])
	modal(t("Brak miejsca?","No room?"),t("Spróbuj ponownie za darmo albo wykorzystaj posiadaną pomoc.","Retry for free or use an owned booster."),actions)

func theme_preview(id: String, rect: Rect2) -> Control:
	var preview = preload("res://scripts/theme_preview.gd").new()
	preview.theme_id = id
	preview.position = rect.position
	preview.size = rect.size
	ui.add_child(preview)
	return preview

func next_campaign_level() -> int:
	var saved: Dictionary = Store.data.campaign.session
	if not saved.is_empty() and not saved.get("ended",true): return int(saved.campaign.level)
	return int(Store.data.campaign.next)

func play_campaign() -> void:
	var saved: Dictionary = Store.data.campaign.session
	if not saved.is_empty() and not saved.get("ended",true):
		model = Board.restore(saved)
		if model!=null:
			Store.bind_followup(run_key(),"campaign",int(model.campaign.level))
			if Campaign.won(model):
				game_screen()
				campaign_win()
			elif model.campaign.failed: campaign_rescue_screen()
			else: game_screen()
			return
	start_campaign(int(Store.data.campaign.next))

func start_campaign(id: int) -> void:
	if Campaign.definition(id).is_empty(): return
	finalize_departed_run()
	finalize_departed_run(Board.restore(Store.data.campaign.session))
	model = Board.new()
	Campaign.begin(model,id)
	Analytics.record("level_start",{"mode":"campaign","level":id})
	Store.count_level(id,"starts")
	Store.bind_followup(run_key(),"campaign",id)
	checkpoint()
	game_screen()

func campaign_win() -> void:
	cancel_drag()
	checkpoint()
	Sound.play("combo")
	var won_attempt: String=model.campaign.attempt
	await get_tree().create_timer(.36).timeout
	if is_instance_valid(self) and model!=null and model.mode=="campaign" and model.campaign.attempt==won_attempt and screen=="game": campaign_result()

func commit_campaign_result() -> bool:
	if model==null or model.mode!="campaign" or not Campaign.won(model): return true
	if model.ended: return true
	if Store.complete_campaign(model):
		Analytics.record("level_complete",{"mode":"campaign","level":int(model.campaign.level)})
		return true
	toast(t("Nie zapisano wyniku. Spróbuj ponownie.","Result not saved. Please retry."))
	return false

func campaign_result() -> void:
	change("campaign_result")
	var id := int(model.campaign.level)
	var art := artwork(ui,Rect2(0,42,720,1080),Crystal.VICTORY)
	art.modulate = Color(.75,.74,.92,.89)
	display_title(t("Poziom %d ukończony","Level %d complete") % id,36,Rect2(40,50,640,86))
	panel(ui,Rect2(44,466,632,187))
	label(ui,Campaign.goals_text(model,Store.data.settings.language),21,Vector2(70,481),Vector2(580,45),WHITE).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var rating := Campaign.star_rating(model)
	label(ui,"★".repeat(rating)+"☆".repeat(3-rating),51,Vector2(44,378),Vector2(632,78),Crystal.GOLD,true)
	label(ui,t("Wynik %d · ruchy %d","Score %d · moves %d") % [model.score,model.moves],22,Vector2(44,532),Vector2(632,44),MUTED,true)
	var completed: Array = Store.data.campaign.completed
	var earns_coins := not completed.any(func(level): return int(level)==id)
	var reward_text := t("+20 monet po zatwierdzeniu","+20 coins when accepted") if earns_coins else t("Poziom zapisany w kampanii","Level saved in campaign")
	label(ui,"◈  "+reward_text,20,Vector2(52,589),Vector2(616,40),Crystal.GOLD,true)
	if id<Campaign.levels().size():
		label(ui,t("Następny: ","Next: ")+Campaign.definition(id+1).title[Store.data.settings.language],23,Vector2(44,668),Vector2(632,70),WHITE,true)
		button(ui,t("Graj — poziom %d  →","Play — level %d  →") % (id+1),Rect2(44,785,632,90),func(): campaign_next(id+1),true)
	else:
		label(ui,t("UKOŃCZONO KAMPANIĘ","CAMPAIGN COMPLETE"),25,Vector2(44,673),Vector2(632,58),Crystal.GOLD,true)
		button(ui,t("Wróć do mapy","Return to map"),Rect2(44,785,632,90),func():
			if commit_campaign_result(): campaign_map(),true)
	if id==10:
		button(ui,t("Użyj motywu ION","Use ION theme") if model.ended else t("Odbierz motyw ION","Claim ION theme"),Rect2(44,901,632,67),func():
			if commit_campaign_result():
				Store.purchase("ion",-1)
				campaign_result())
	if model.can_undo(): button(ui,t("Cofnij przed zatwierdzeniem · Boostery","Undo before accepting · Boosters"),Rect2(44,1010,632,64),func(): open_tactical("undo")).add_theme_font_size_override("font_size",18)
	button(ui,t("Zatwierdź i wróć do menu","Accept and return to menu"),Rect2(44,1100,632,65),func():
		if commit_campaign_result(): menu()).add_theme_font_size_override("font_size",20)
	var shop_label := t("Odbierz monety i otwórz sklep","Collect coins and open shop") if earns_coins else t("Otwórz sklep","Open shop")
	button(ui,shop_label,Rect2(44,1180,632,60),func():
		if commit_campaign_result():
			shop_from_reward = true
			shop()).add_theme_font_size_override("font_size",20)

func campaign_failure() -> void:
	cancel_drag()
	if not model.campaign.failed: Analytics.record("level_fail",{"mode":"campaign","level":int(model.campaign.level)})
	model.campaign.failed = true
	if not model.campaign.rescue_used and not model.campaign.offered:
		model.campaign.plan = Campaign.rescue_plan(model)
		model.campaign.offered = true
		Store.count_rescue("offers")
	checkpoint()
	campaign_rescue_screen()

func campaign_rescue_screen() -> void:
	change("campaign_rescue")
	var c: Dictionary = model.campaign
	display_title(t("Jeszcze jedna próba","One more try"),36,Rect2(36,24,648,65))
	label(ui,t("POZIOM %d","LEVEL %d") % int(c.level),16,Vector2(36,86),Vector2(648,32),Crystal.GOLD,true)
	label(ui,Campaign.failure_text(model,Store.data.settings.language),23,Vector2(36,115),Vector2(648,90),CYAN,true).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var preview := View.new()
	preview.model = model
	preview.active = true
	preview.show_tray = false
	preview.position = Vector2(152,117)
	preview.scale = Vector2.ONE*.58
	preview.rescue_preview = c.plan if not c.rescue_used else {}
	ui.add_child(preview)
	label(ui,t("Twój wynik: %d","Your score: %d") % model.score,22,Vector2(36,623),Vector2(648,46),WHITE,true)
	button(ui,t("Zagraj ponownie za darmo","Play again for free"),Rect2(44,680,632,64),func():
		result_next("campaign",int(c.level)),true).add_theme_font_size_override("font_size",23)
	var trial_hammer := int(c.get("bonus_hammer",0))>0
	var owned_count := int(c.get("bonus_hammer",0)) if trial_hammer else int(Store.data.boosts.hammer)
	button(ui,(t("Użyj młotka z próby ×%d","Use this attempt's hammer ×%d") if trial_hammer else t("Użyj posiadanego młotka ×%d","Use an owned hammer ×%d")) % owned_count,Rect2(44,754,632,54),begin_failure_hammer,false,owned_count<1).add_theme_font_size_override("font_size",19)
	panel(ui,Rect2(44,822,632,264))
	if c.rescue_used:
		var icon := TextureRect.new()
		icon.texture = preload("res://assets/ui/hammer.svg")
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.position = Vector2(70,835)
		icon.size = Vector2(38,38)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui.add_child(icon)
	label(ui,t("Reklama","Advertisement"),17,Vector2(122 if c.rescue_used else 70,834),Vector2(470,38),PURPLE,true,HORIZONTAL_ALIGNMENT_LEFT)
	campaign_reward_button = button(ui,"",Rect2(64,882,592,68),campaign_watch_ad)
	campaign_reward_button.add_theme_font_size_override("font_size",21)
	var description := t("Obejrzyj reklamę i rozpocznij ten poziom z jednym młotkiem","Watch an ad and start this level with one hammer")
	if not c.rescue_used:
		description = t("Kontynuuj tę samą partię z pasującą figurą (zielony obrys) i 3 dodatkowymi ruchami.","Continue this run with a fitting block (green outline) and 3 extra moves.")
		if not c.plan.clear.is_empty(): description = t("Ratunek usunie pomarańczowy obszar 3×3. Otrzymasz pasującą figurę i 3 dodatkowe ruchy.","Rescue clears the orange 3×3 area and gives a fitting block plus 3 extra moves.")
	label(ui,description,19,Vector2(70,968),Vector2(580,94),WHITE).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	campaign_retry_button = button(ui,t("Ponów pobieranie","Retry loading"),Rect2(430,1110,246,60),func(): Ads.retry(); update_campaign_reward_button())
	campaign_retry_button.add_theme_font_size_override("font_size",16)
	ad_state_label = label(ui,Ads.status_text(),16,Vector2(44,1108),Vector2(360,68),MUTED)
	ad_state_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	update_campaign_reward_button()
	button(ui,t("Boostery","Boosters"),Rect2(44,1200,306,54),func(): open_tactical("undo")).add_theme_font_size_override("font_size",19)
	button(ui,t("Menu główne","Main menu"),Rect2(370,1200,306,54),menu).add_theme_font_size_override("font_size",19)

func update_campaign_reward_button() -> void:
	if screen!="campaign_rescue" or not is_instance_valid(campaign_reward_button) or model==null or model.mode!="campaign": return
	var ready := Ads.reward_available()
	campaign_reward_button.disabled = not ready
	campaign_reward_button.text = t("▶ Zacznij z młotkiem 3×3","▶ Start with a 3×3 hammer") if model.campaign.rescue_used else t("▶ Kontynuuj tę partię","▶ Continue this run")
	if ready:
		var flag := "hammer_offer_seen" if model.campaign.rescue_used else "rescue_ready_offer_seen"
		if not model.campaign.get(flag,false):
			model.campaign[flag] = true
			if model.campaign.rescue_used: Store.count_hammer_restart("offers")
			else: Store.count_rescue("available_offers")
			checkpoint()
	if is_instance_valid(campaign_retry_button):
		campaign_retry_button.visible = not ready
		campaign_retry_button.disabled = Ads.reward_is_loading() or Ads.fullscreen or Ads.reward_cooldown_seconds()>0
	if is_instance_valid(ad_state_label): ad_state_label.text = Ads.status_text()

func campaign_watch_ad() -> void:
	if screen!="campaign_rescue" or model==null or model.mode!="campaign" or not model.campaign.failed or not Ads.reward_available(): return
	var attempt: String = model.campaign.attempt
	var hammer_restart: bool = model.campaign.rescue_used
	if hammer_restart: Store.count_hammer_restart("clicks")
	else: Store.count_rescue("clicks")
	if not Store.save(): return
	campaign_ad_attempt = attempt
	campaign_ad_kind = "hammer_restart" if hammer_restart else "continuation"
	campaign_ad_shown = false
	Ads.reward(func():
		var granted: bool = Store.claim_campaign_hammer_restart(attempt) if hammer_restart else Store.claim_campaign_rescue(attempt)
		if granted:
			model = Board.restore(Store.data.campaign.session)
			game_screen()
			toast(t("Nowa próba · Młotek ×1","New attempt · Hammer ×1") if hammer_restart else t("Ratunek zapisany. Masz 3 dodatkowe ruchy!","Rescue saved. You have 3 extra moves!")),"hammer_restart" if hammer_restart else "rescue")

func _campaign_ad_presented() -> void:
	if campaign_ad_attempt.is_empty() or campaign_ad_shown: return
	var saved: Dictionary = Store.data.campaign.session
	if not saved.is_empty() and saved.campaign.attempt==campaign_ad_attempt and saved.campaign.failed:
		campaign_ad_shown = true
		if campaign_ad_kind=="hammer_restart": Store.count_hammer_restart("shown")
		else: Store.count_rescue("shown")
		Store.save()

func earned_themes() -> void:
	change("earned_themes")
	header(t("Motywy zdobyte w grze","Themes earned by playing"))
	for i in 2:
		var id: String = ["ion","tidal"][i]
		var y := 220+i*440
		panel(ui,Rect2(44,y,632,400))
		label(ui,id.to_upper(),32,Vector2(70,y+25),Vector2(580,50),CYAN,true)
		theme_preview(id,Rect2(84,y+100,552,120))
		var owned: bool = id in Store.data.themes
		label(ui,t("Ukończ poziom 10","Complete level 10") if id=="ion" else t("Daily · %d z 5 różnych dni","Daily · %d of 5 different days") % mini(5,Store.daily_stamps()),20,Vector2(70,y+230),Vector2(580,48),MUTED)
		button(ui,t("Użyj motywu","Use theme") if owned else t("Jeszcze nieodblokowany","Not unlocked yet"),Rect2(70,y+300,580,68),func(): Store.purchase(id,-1); earned_themes(),owned,not owned)

func tester_screen() -> void:
	change("tester")
	header(t("Diagnostyka testera","Tester diagnostics"))
	label(ui,t("Liczniki lokalne od aktualizacji kampanii.
Ten zapis urządzenia • bez serwera i wysyłania danych.","Local counters since the campaign update.
This device save • no server or data uploads."),18,Vector2(44,155),Vector2(632,100),CYAN).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(44,275)
	scroll.size = Vector2(632,600)
	ui.add_child(scroll)
	var details := label(scroll,Store.tester_details()+"\n\n"+Ads.details_text(),17,Vector2.ZERO,Vector2(600,600),WHITE,false,HORIZONTAL_ALIGNMENT_LEFT)
	tester_report_label = details
	details.clip_text = false
	details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details.custom_minimum_size.x = 600
	details.size_flags_vertical = Control.SIZE_EXPAND_FILL
	button(ui,t("Ponów pobieranie reklamy","Retry loading ad"),Rect2(44,910,632,70),func(): Ads.retry(); tester_screen()).add_theme_font_size_override("font_size",20)
	button(ui,t("Kopiuj szczegóły","Copy details"),Rect2(44,1000,632,70),func(): DisplayServer.clipboard_set(Store.tester_details()+"\n\n"+Ads.details_text()); toast(t("Skopiowano raport.","Report copied.")))
	button(ui,t("Wróć do poziomu","Back to level"),Rect2(44,1100,632,70),func():
		if model!=null and model.mode=="campaign" and model.campaign.failed: campaign_rescue_screen()
		else: menu())

func finalize_departed_run(source = null) -> void:
	# A failed board is resumable until the player chooses to leave it. Inspect
	# its saved copy as well when starting after a cold application launch.
	var board=source if source!=null else model
	if board==null or board.completion_recorded: return
	if board.mode=="campaign" and Campaign.won(board):
		Store.complete_campaign(board)
		return
	var finished: bool=board.ended or (board.mode=="campaign" and board.campaign.failed) or not board.has_moves() or (board.mode=="time" and board.remaining<=0)
	if not finished: return
	if board.mode!="campaign" and board.run_id.is_empty(): board.run_id=Crypto.new().generate_random_bytes(16).hex_encode()
	var key: String="campaign:"+str(board.campaign.attempt) if board.mode=="campaign" else str(board.run_id)
	Store.record_completed_run(key)
	board.completion_recorded=true
	if board.mode=="campaign": Store.data.campaign.session=board.snapshot()
	else: Store.data.session=board.snapshot()
	Store.save()

func campaign_next(next_level: int) -> void:
	if screen!="campaign_result" or not commit_campaign_result(): return
	result_next("campaign",next_level)

func result_next(mode: String, level := 0) -> void:
	if not screen in ["campaign_result","campaign_rescue","result","rescue"] or transition_pending or Ads.fullscreen: return
	var boundary: String="campaign_win_next" if screen=="campaign_result" else ("campaign_retry" if mode=="campaign" else mode+"_retry")
	var source_level:=int(model.campaign.level) if model.mode=="campaign" else 0
	finalize_departed_run()
	transition_pending=true
	screen="ad_transition"
	Ads.transition(func():
		if not is_instance_valid(self): return
		transition_pending=false
		if mode=="campaign": start_campaign(level)
		else: new_game(mode)
		if not app_active:
			resume_transition_on_focus=true
			pause_game(),{"boundary":boundary,"source_level":source_level,"next_level":level,"next_mode":mode})

func begin_failure_hammer() -> void:
	if screen!="campaign_rescue": return
	failure_hammer_from_stock=int(model.campaign.get("bonus_hammer",0))<1
	if failure_hammer_from_stock and Store.data.boosts.hammer<1: return
	failure_hammer_mode=true
	game_screen()
	select_hammer()
	game_instruction.text=t("Wybierz obszar 3×3. Zużyjesz 1 młotek; odzyskasz miejsce i co najmniej 1 ruch.","Choose a 3×3 area. Spend 1 hammer; regain room and at least 1 move.")

func add_daily_double_offer(rect: Rect2) -> void:
	var day: String = model.day if screen=="result" else Store.today()
	if Store.daily_double_offer(day).is_empty(): return
	daily_double_button=button(ui,"",rect,func(): claim_daily_with_ad(day),false,true)
	daily_double_button.add_theme_font_size_override("font_size",18)
	update_daily_double_button()

func update_daily_double_button() -> void:
	if not is_instance_valid(daily_double_button) or not screen in ["result","daily"]: return
	var day: String = model.day if screen=="result" and model!=null else Store.today()
	var entry:=Store.daily_double_offer(day)
	if entry.is_empty():
		daily_double_button.hide()
		return
	daily_double_button.text=t("Daily podwojono ✓","Daily doubled ✓") if entry.claimed else t("Reklama: +%d monet · Daily 80 → 160","Ad: +%d coins · Daily 80 → 160") % int(entry.amount)
	daily_double_button.disabled=entry.claimed or not Ads.reward_available()
	daily_double_button.tooltip_text=Ads.status_text()
	if not entry.claimed and Ads.reward_available() and not entry.offered:
		entry.offered=true
		Store.metric("daily_double_offers")
		Store.save()

func claim_daily_with_ad(day: String) -> void:
	var entry:=Store.daily_double_offer(day)
	if entry.is_empty() or entry.claimed or not Ads.reward_available(): return
	var token:=Store.begin_daily_double(day)
	if token.is_empty(): return
	Ads.reward(func():
		if Store.claim_daily_double(day,token):
			if screen=="daily": daily_screen()
			elif screen=="result": result_screen()
			toast(t("Daily: +80 monet. Podwojenie zapisane.","Daily: +80 coins. Double reward saved.")),"daily_double")

func resume_result_hammer() -> void:
	if screen!="result" or model.mode=="daily" or Store.data.boosts.hammer<1 or (model.mode=="time" and model.remaining<=0): return
	if model.ended: Store.data.stats.games=maxi(0,int(Store.data.stats.games)-1)
	model.ended=false
	checkpoint()
	game_screen()
	select_hammer()

func booster_name(kind: String) -> String:
	return {"hammer":t("Młotek 3×3","3×3 Hammer"),"shuffle":t("Zmiana figur","Shuffle"),"rotate":t("Obrót","Rotate"),"undo":t("Cofnij ruch","Undo move")}.get(kind,kind)

func total_boosters() -> int:
	var count:=0
	for kind in BoosterRules.TYPES: count+=Store.booster_count(kind,model)
	return count

func open_tactical(focus := "rotate") -> void:
	if model==null or Ads.fullscreen: return
	cancel_drag();checkpoint();tactical_panel(focus)

func return_booster_board() -> void:
	if model==null: menu();return
	var saved=Store.saved_board(run_key())
	if saved!=null: model=saved
	if model.mode=="campaign" and Campaign.won(model): campaign_result()
	elif model.mode=="campaign" and model.campaign.failed: campaign_rescue_screen()
	elif not model.has_moves() and not model.ended: no_moves()
	else:
		game_screen()
		if not app_active: pause_game()

func tactical_panel(focus := "rotate") -> void:
	if model==null: return
	var saved=Store.saved_board(run_key())
	if saved!=null: model=saved
	booster_focus=focus if focus in BoosterRules.TYPES else "rotate"
	change("tactical")
	notice.position=Vector2(36,168);notice.size=Vector2(648,24)
	button(ui,"‹",Rect2(36,38,64,64),return_booster_board)
	label(ui,t("BOOSTERY","BOOSTERS"),30,Vector2(120,38),Vector2(480,64),WHITE,true)
	label(ui,t("Wybierz przedmiot. Użycie i doładowanie są osobnymi decyzjami.","Choose an item. Claiming and using it are separate decisions."),17,Vector2(36,112),Vector2(648,50),MUTED).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var descriptions: Dictionary={"hammer":t("Wskaż obszar 3×3 i usuń do 9 zajętych pól.","Choose a 3×3 area. Clear up to 9 filled cells."),"shuffle":t("Nowe trzy figury; zachowaj planszę i wynik. Classic / Time Attack.","Three new pieces; keep board and score. Classic / Time Attack."),"rotate":t("Wybierz figurę z tacki, zobacz obrót 90° i potwierdź.","Choose a tray piece, preview its 90° turn and confirm."),"undo":t("Przywróć ostatni ruch, linie i figury. Kampania / Classic, przed wynikiem.","Restore last placement, lines and pieces. Campaign / Classic before settlement.")}
	for i in BoosterRules.TYPES.size():
		var kind: String=BoosterRules.TYPES[i]
		var y:=198+i*174
		panel(ui,Rect2(36,y,648,160))
		var icon:=TextureRect.new();icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;icon.texture=load("res://assets/ui/"+kind+".svg");icon.position=Vector2(54,y+19);icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;icon.size=Vector2(44,44);icon.mouse_filter=Control.MOUSE_FILTER_IGNORE;ui.add_child(icon)
		label(ui,booster_name(kind)+" ×"+str(Store.booster_count(kind,model)),23,Vector2(114,y+12),Vector2(376,52),CYAN if kind==booster_focus else WHITE,true,HORIZONTAL_ALIGNMENT_LEFT)
		label(ui,descriptions[kind],17,Vector2(56,y+76),Vector2(598,70),MUTED,false,HORIZONTAL_ALIGNMENT_LEFT).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		var owned:=Store.booster_count(kind,model)>0
		var useful:=BoosterRules.useful(model,kind)
		button(ui,t("Użyj","Use") if owned else t("Wybierz","Select"),Rect2(504,y+14,150,49),func():
			if owned: use_panel_booster(kind)
			else: tactical_panel(kind),kind==booster_focus,owned and not useful).add_theme_font_size_override("font_size",18)
	panel(ui,Rect2(36,910,648,228))
	label(ui,booster_name(booster_focus),20,Vector2(56,916),Vector2(608,36),PURPLE,true)
	booster_offer=button(ui,"",Rect2(56,960,608,66),watch_booster_refill,true,true)
	booster_offer.add_theme_font_size_override("font_size",18)
	booster_status=label(ui,"",16,Vector2(56,1038),Vector2(608,86),MUTED)
	booster_status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label(ui,t("Doładowania za reklamę w tej próbie: %d/%d","Ad refills in this attempt: %d/%d") % [model.refill_receipts.size(),int(BoosterRules.LIMITS.reward_refills_per_run)],17,Vector2(36,1146),Vector2(648,34),CYAN)
	button(ui,t("Wróć do planszy","Back to board"),Rect2(36,1194,648,58),return_booster_board).add_theme_font_size_override("font_size",20)
	update_tactical_offer()

func update_tactical_offer() -> void:
	if screen!="tactical" or not is_instance_valid(booster_offer): return
	var kind:=booster_focus
	booster_offer.disabled=true
	if Store.booster_count(kind,model)>0:
		booster_offer.text=t("Masz ten przedmiot — wybierz „Użyj” powyżej","You own this item — select Use above")
		booster_status.text=t("Reklama nie jest potrzebna. Inne narzędzia zamykają bieżącą historię cofania.","No ad is needed. Other tools close the current undo history.")
	elif not BoosterRules.useful(model,kind):
		booster_offer.text=t("Ten przedmiot teraz nie pomoże","This item is not useful right now")
		booster_status.text=t("Cofnięcie: ostatnie ułożenie przed rozliczeniem, kampania i Classic. Daily bez pomocników.","Undo: last placement before settlement, campaign and Classic. Daily has no boosters.")
	elif model.refill_receipts.size()>=int(BoosterRules.LIMITS.reward_refills_per_run):
		booster_offer.text=t("Wykorzystano 2 doładowania w tej próbie","Both ad refills used in this attempt")
		booster_status.text=t("Możesz od razu wrócić do gry. Przedmioty w plecaku pozostają dostępne.","Return to play immediately. Owned items remain available.")
	else:
		var awards: Dictionary={"rotate":t("1 obrót","1 rotation"),"undo":t("1 cofnięcie","1 undo"),"hammer":t("1 młotek","1 hammer"),"shuffle":t("1 zmianę","1 shuffle")}
		booster_offer.text=(t("▶ Obejrzyj reklamę · odbierz %s","▶ Watch an ad · claim %s") % awards[kind]) if Ads.reward_available() else (t("Ładowanie reklamy…","Loading ad…") if Ads.reward_is_loading() else t("Ponów pobieranie reklamy","Retry loading ad"))
		booster_offer.disabled=Ads.fullscreen or Ads.reward_is_loading() or Ads.reward_cooldown_seconds()>0
		booster_status.text=t("Nagroda trafia do plecaka. Sam zdecydujesz, kiedy jej użyć. ","Reward goes to inventory. You decide when to use it. ")+Ads.status_text()
		if Ads.reward_available(): Store.note_refill_offer(run_key(),kind)

func watch_booster_refill() -> void:
	if screen!="tactical" or Ads.fullscreen: return
	if not Ads.reward_available(): Ads.retry();update_tactical_offer();return
	var key:=run_key();var kind:=booster_focus
	var receipt:=Store.begin_refill(key,kind)
	if receipt.is_empty(): return
	model=Store.saved_board(key)
	Ads.reward(func():
		if model!=null and run_key()==key and screen=="game": checkpoint()
		if Store.claim_refill(key,kind,receipt):
			if model!=null and run_key()==key:
				model=Store.saved_board(key)
				if screen=="tactical": tactical_panel(kind)
			toast(t("Zapisano +1: ","Saved +1: ")+booster_name(kind)),"booster_"+kind)

func use_panel_booster(kind: String) -> void:
	if model==null or not BoosterRules.useful(model,kind) or Store.booster_count(kind,model)<1: return
	if kind=="undo":
		if Store.apply_tactical(run_key(),"undo"):
			model=Store.saved_board(run_key());game_screen();toast(t("Cofnięto ostatnie ułożenie. Wynik i figury przywrócone.","Last placement undone. Score and pieces restored."))
	elif kind=="rotate":
		game_screen();rotate_selecting=true
		view.rotate_slots=[0,1,2].filter(func(slot):return model.can_rotate(slot));view.queue_redraw()
		game_instruction.text=t("OBRÓT: wybierz figurę z turkusowym obrysem. Dotknij Wstecz, aby anulować.","ROTATE: choose a teal-outlined piece. Back cancels.");game_instruction.show()
	elif kind=="hammer":
		if model.mode=="campaign" and model.campaign.failed: screen="campaign_rescue";begin_failure_hammer()
		else: game_screen();select_hammer()
	elif kind=="shuffle": game_screen();use_shuffle()

func rotation_preview(slot: int) -> void:
	if not model.can_rotate(slot): return
	var key:=run_key();var original: Array=model.hand[slot].shape.duplicate(true)
	change("rotate_preview")
	button(ui,"‹",Rect2(44,60,68,68),return_booster_board)
	label(ui,t("Obrót o 90°","Rotate 90°"),30,Vector2(130,60),Vector2(460,68),WHITE,true)
	label(ui,t("PRZED                         PO OBRÓCIE","BEFORE                         AFTER"),23,Vector2(44,244),Vector2(632,52),CYAN,true)
	var preview=preload("res://scripts/booster_preview.gd").new();preview.before_shape=original;preview.after_shape=Board.rotated(original);preview.position=Vector2(44,340);preview.size=Vector2(632,230);ui.add_child(preview)
	label(ui,t("Zużyjesz 1 obrót dopiero po potwierdzeniu.","One rotation is spent only after confirmation."),22,Vector2(44,642),Vector2(632,90),WHITE).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	button(ui,t("Potwierdź obrót · 1 szt.","Confirm rotation · 1 item"),Rect2(44,790,632,78),func():
		if model!=null and run_key()==key and model.hand[slot].get("shape",[])==original and Store.apply_tactical(key,"rotate",slot):
			model=Store.saved_board(key);game_screen();Sound.play("place"),true)
	button(ui,t("Wybierz inną figurę","Choose another piece"),Rect2(44,900,632,70),func(): use_panel_booster("rotate"))
	button(ui,t("Anuluj — zachowaj obrót","Cancel — keep rotation"),Rect2(44,1000,632,70),return_booster_board)
