extends "res://tests/gui_crystal_slice.gd"

const BillingFixtures = preload("res://tests/billing.gd")
const AdsFixtures = preload("res://tests/monetization.gd")

func labeled_capture(name: String) -> void:
	var stamp: Label = main.label(main.stage,"KONTROLOWANE ZDARZENIA SDK · BEZ TRANSAKCJI I EMISJI",14,Vector2(12,5),Vector2(696,42),Color("fff0b8"),true)
	stamp.add_theme_color_override("font_outline_color",Color("070b11"))
	stamp.add_theme_constant_override("outline_size",6)
	await capture(name)
	stamp.queue_free()
	await process_frame

func scroll_shop(offset: int) -> void:
	await process_frame
	main.premium_scroll.scroll_vertical = offset
	await process_frame

func run() -> void:
	var store := root.get_node("Store")
	var billing := root.get_node("Billing")
	var ads := root.get_node("Ads")
	store.data = store.defaults()
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.background.motion = false
	root.size = Vector2i(1080,2400)
	await create_timer(.8).timeout
	await capture("01-menu")
	await real_click("Mapa kampanii")
	check(main.screen=="campaign_map","menu opens the illustrated map")
	await capture("02-mapa")
	main.campaign_map(1)
	await capture("03-zablokowany-swiat")
	main.campaign_map(0)
	await real_click("1")
	check(main.screen=="game","map opens the available level")
	await capture("04-plansza")
	await drag_real(0,Vector2i(5,7))
	await create_timer(.45).timeout
	check(main.screen=="campaign_result","actual placement completes level one")
	await capture("05-wygrana")
	await real_click("Odbierz monety i otwórz sklep")
	check(main.screen=="shop","confirmed reward leads to shop")
	await capture("06-sklep-motywy")
	main.premium_shop()
	await capture("07-sklep-neon-plus-brak-katalogu")
	await scroll_shop(550)
	await capture("08-sklep-pakiety-pomocnikow")
	await scroll_shop(1560)
	await capture("09-sklep-krysztaly-niedostepne")
	main.crystal_themes()
	await capture("10-kolekcja-krysztalowa")
	main.daily_screen()
	await capture("11-daily")
	store.daily_reward(store.today())
	main.daily_screen()
	await capture("12-daily-oferta-podwojenia")
	main.progress_screen()
	await capture("13-misje-skrzynia-reklamowa")
	main.season_screen()
	await capture("14-wydarzenie")
	main.settings()
	await capture("15-ustawienia")
	main.ad_status()
	await capture("16-diagnostyka-reklam-offline")
	main.boosters(false)
	await capture("17-pakiet-ratunkowy-bez-reklamy")
	main.lab()
	await capture("18-neon-lab")
	main.start_campaign(2)
	await drag_real(0,Vector2i(0,5))
	await drag_real(1,Vector2i(0,0))
	await drag_real(2,Vector2i(2,2))
	check(main.screen=="campaign_rescue","campaign can fail through legal input")
	await capture("19-porazka-opcja-ratunku")
	main.open_tactical("rotate")
	await capture("20-panel-taktyczny")
	main.new_game("classic")
	main.model.score = int(store.data.best.classic)+100
	main.finish()
	await capture("21-classic-podwojenie-i-druga-szansa")
	main.new_game("time")
	root.size = Vector2i(1600,2560)
	await capture("22-tablet-time-attack")
	root.size = Vector2i(720,1280)
	await capture("23-telefon-9x16")
	root.size = Vector2i(1080,2400)

	var native = BillingFixtures.NativeProbe.new()
	billing.native = native
	billing.state = "ready"
	var products: Array = []
	for id in main.Catalog.PRODUCTS:
		products.append({"id":id,"price":"9,99 zł"})
	billing._native_event(JSON.stringify({"type":"catalog","products":products}))
	main.premium_shop()
	check(billing.available(main.Catalog.STARTER),"store receives the test catalog through its callback")
	await labeled_capture("24-fixture-katalog-i-pakiet-startowy")
	await scroll_shop(1800)
	await labeled_capture("25-fixture-ceny-krysztalow")
	await scroll_shop(2250)
	await labeled_capture("26-fixture-pakiet-sezonowy")
	main.parent_purchase(main.Catalog.STARTER)
	check(main.screen=="parent_gate" and native.buys.is_empty(),"parent gate precedes native checkout")
	await labeled_capture("27-fixture-bramka-rodzica")
	main.premium_shop()
	billing._native_event('{"type":"pending"}')
	check(billing.pending,"pending callback activates pending UI")
	await labeled_capture("28-fixture-zakup-oczekuje")
	billing._native_event('{"type":"ownership","pending":false}')
	billing.active_product = main.Catalog.STARTER
	billing._native_event('{"type":"cancelled"}')
	await labeled_capture("29-fixture-zakup-anulowany")
	billing._native_event(JSON.stringify({"type":"verified","id":main.Catalog.STARTER,"receipt":"e".repeat(64)}))
	check("sapphire" in store.data.themes,"verified test payload grants the durable item")
	await labeled_capture("30-fixture-zapis-zakupu")
	billing.restore()
	billing._native_event('{"type":"ownership","permanent":["starter_pack"],"pending":false}')
	check(native.restores==1,"restore queries the native bridge")
	await labeled_capture("31-fixture-przywrocenie")
	billing.native = null
	billing.products.clear()

	var old_reward = RewardedAd._plugin
	var old_loader = RewardedAdLoader._plugin
	var native_reward = AdsFixtures.Fixtures.RewardProbe.new()
	native_reward.mode = "earned"
	RewardedAd._plugin = native_reward
	RewardedAdLoader._plugin = native_reward
	var adapter = load("res://tests/reward_retry_probe.gd").new()
	adapter.initialized = true
	adapter.consent_ready = true
	adapter.webview_ready = true
	ads.adapter = adapter
	ads.last_reward = -10000
	adapter.changed.connect(func(): ads.availability_changed.emit())
	adapter.reward_presented.connect(func(): ads.reward_presented.emit())
	adapter.visibility.connect(func(active):
		ads.fullscreen = active
		ads.fullscreen_changed.emit(active))
	adapter.load_rewarded()
	await create_timer(.4).timeout
	check(ads.reward_available(),"controlled native loader makes rewarded offer ready")
	main.start_campaign(2)
	main.model.campaign.rescue_used = true
	main.campaign_failure()
	await labeled_capture("32-fixture-restart-z-mlotkiem")
	main.progress_screen()
	await labeled_capture("33-fixture-skrzynia-gotowa")
	await real_click("Reklama · skrzynia")
	await create_timer(.3).timeout
	check(not store.rewarded_chest_available(store.today()),"earned callback pays the chest once")
	await labeled_capture("34-fixture-skrzynia-odebrana")
	if adapter.rewarded!=null: adapter.rewarded.destroy()
	adapter.free()
	ads.adapter = null
	RewardedAd._plugin = old_reward
	RewardedAdLoader._plugin = old_loader
	main.new_game("classic")
	main.model.rng.seed = 2483
	main.model.deal()
	for _move in 12:
		var placed := false
		for slot in 3:
			if main.model.hand[slot].is_empty(): continue
			for position in 64:
				var at := Vector2i(position%8,position/8)
				if main.model.can_place(main.model.hand[slot].shape,at):
					main.apply_move(slot,at)
					placed = true
					break
			if placed: break
		if not placed or main.screen!="game": break
	check(main.model.moves>=7,"populated board uses legal moves")
	if main.screen=="game": await capture("35-plansza-w-srodku-partii")
	main.queue_free()
	root.get_node("Sound").shutdown()
	await create_timer(.15).timeout
	quit(0 if failures==0 else 1)
