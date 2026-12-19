# Main menu (Design/UI/01_menu.png)
extends Control

var _overlay: Control
# training arena choices (kept while the game runs)
static var _t_diff := 1
static var _t_bots := 3
static var _t_minutes := 5
var _name_in: LineEdit
var _name_msg: Label
var _after_profile := Callable()   # Host/Join waiting for the profile to be made
var _stage: Control
var _chip: Button


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	UI.fill(self, UI.NIGHT)
	UI.arena_bg(self)
	var shade := TextureRect.new()   # dark on the left, fading to the right
	var g := Gradient.new()
	g.set_color(0, Color(0.07, 0.063, 0.063, 0.96))
	g.add_point(0.55, Color(0.07, 0.063, 0.063, 0.55))
	g.set_color(g.get_point_count() - 1, Color(0.07, 0.063, 0.063, 0.15))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	shade.texture = gt
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	UI.add_corners(self)

	var s := UI.stage(self)
	UI.place(s, UI.label("Build 0.1", "cap", 13, Color(UI.INK, 0.8)), Vector2(54, 46))
	UI.place(s, UI.status("LAN lobbies"), Vector2(1250, 46))
	_stage = s
	_refresh_chip()
	UI.place(s, UI.label("Every player for themselves", "cap", 16, UI.RUST), Vector2(134, 150))
	UI.place(s, UI.label("GUNGAME", "big", 150), Vector2(128, 132))
	UI.place(s, UI.label("OFFLINE", "big", 150, UI.RUST), Vector2(190, 264))
	var line := ColorRect.new()
	line.color = Color(UI.INK, 0.25)
	line.size = Vector2(480, 2)
	UI.place(s, line, Vector2(134, 472))
	var tag := UI.label("Grab power-ups. Rack up kills.\nTop the board. Top of the hill.", "typ", 17, Color(UI.INK, 0.85))
	UI.place(s, tag, Vector2(134, 490))

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	UI.place(s, col, Vector2(134, 575))
	var host_btn := UI.button("HOST LOBBY", "01", "pri", Vector2(420, 72))
	# second row: Join and Training (play alone against bots) side by side
	var join_btn := UI.button("JOIN LOBBY", "02", "out", Vector2(204, 64))
	var train_btn := UI.button("TRAINING", "03", "out", Vector2(204, 64))
	# then two rows of two: How to play / Profile, Settings / Quit
	var how_btn := UI.button("HOW TO PLAY", "04", "plain", Vector2(204, 64))
	var prof_btn := UI.button("PROFILE", "05", "plain", Vector2(204, 64))
	var set_btn := UI.button("SETTINGS", "06", "plain", Vector2(204, 64))
	var quit_btn := UI.button("QUIT", "07", "plain", Vector2(204, 64))
	var rows := []
	for pair in [[join_btn, train_btn], [how_btn, prof_btn], [set_btn, quit_btn]]:
		var r := HBoxContainer.new()
		r.add_theme_constant_override("separation", 12)
		r.add_child(pair[0])
		r.add_child(pair[1])
		rows.append(r)
	for b in [host_btn] + rows:
		col.add_child(b)
	train_btn.pressed.connect(_show_training)
	quit_btn.pressed.connect(func(): get_tree().quit())
	host_btn.pressed.connect(_on_host)
	join_btn.pressed.connect(func(): _need_profile(func(): Game.goto(Game.JOIN)))
	how_btn.pressed.connect(_show_how_to_play)
	prof_btn.pressed.connect(_show_profile)
	set_btn.pressed.connect(_show_settings)

	var keys := HBoxContainer.new()
	keys.add_theme_constant_override("separation", 22)
	for pair in [["WASD", "MOVE"], ["MOUSE", "AIM"], ["LMB", "FIRE"], ["SPACE", "DASH"]]:
		var k := HBoxContainer.new()
		k.add_theme_constant_override("separation", 6)
		k.add_child(UI.label(pair[0], "text", 16))
		var small := UI.label(pair[1], "text", 12, UI.MUTED)
		small.size_flags_vertical = Control.SIZE_SHRINK_END
		k.add_child(small)
		keys.add_child(k)
	UI.place(s, keys, Vector2(1062, 836))

	if Game.pending_notice != "":
		UI.toast(self, Game.pending_notice)
		Game.pending_notice = ""


## Top-right chip: who you are; click it to change your profile.
func _refresh_chip() -> void:
	if _chip:
		_chip.queue_free()
	var has := Prefs.has_profile()
	_chip = UI.button(Prefs.player_name.to_upper() if has else "CREATE PROFILE",
		"PROFILE", "out" if has else "pri", Vector2(300, 48), 18)
	UI.place(_stage, _chip, Vector2(910, 30))
	_chip.pressed.connect(_show_profile)


func _on_host() -> void:
	if not Prefs.has_profile():
		_need_profile(_on_host)
		return
	var err := Game.host_lobby()
	if err != "":
		UI.toast(self, err)


## Runs `then` now if this PC has a profile, otherwise opens the Profile
## screen first and runs it once a name is saved.
func _need_profile(then: Callable) -> void:
	if Prefs.has_profile():
		then.call()
		return
	_show_profile()
	_after_profile = then
	_name_msg.text = "Make your profile first. Pick a name to play under."
	_name_msg.add_theme_color_override("font_color", UI.RUST)


func _close_overlay() -> void:
	_after_profile = Callable()
	_name_in = null
	if _overlay:
		_overlay.queue_free()
		_overlay = null


func _make_overlay(title: String) -> Control:
	_close_overlay()
	_overlay = Control.new()
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_overlay)
	UI.fill(_overlay, Color(0.055, 0.047, 0.043, 0.85))
	var s := UI.stage(_overlay)
	var p := UI.panel(Rect2(420, 190, 600, 520))
	s.add_child(p)
	UI.place(p, UI.label(title, "big", 48), Vector2(48, 36))
	var back := UI.button("BACK", "ESC", "out", Vector2(504, 60))
	UI.place(p, back, Vector2(48, 424))
	back.pressed.connect(_close_overlay)
	return p


func _show_how_to_play() -> void:
	var p := _make_overlay("HOW TO PLAY")
	var t := UI.label(
		"WASD        move\nMouse       aim\nLeft click  fire (hold)\nR           reload\nSpace/Shift dash\nTab         scores\nEsc         menu / quit\n\n" +
		"Free for all. Most kills when the\ntimer runs out wins. Walk off an edge\nto come back on the other side (-10 HP).",
		"typ", 18, Color(UI.INK, 0.85))
	UI.place(p, t, Vector2(48, 110))


## Training arena: pick how hard the bots are, how many, and how long.
func _show_training() -> void:
	var p := _make_overlay("TRAINING")
	UI.place(p, UI.label("Practice alone against AI bots. No network needed.", "typ", 15, Color(UI.INK, 0.7)),
		Vector2(48, 104))
	var notes := ["Slow to react, wobbly aim, short bursts.", "Strafes, grabs heals and power-ups.",
		"Fast reactions, leads its shots, dodges."]
	var y := 140
	UI.place(p, UI.label("Difficulty", "cap", 14, UI.RUST), Vector2(48, y))
	var diff_row := _choice_row(Game.DIFFICULTIES, _t_diff, 160, func(i): _t_diff = i; _show_training())
	UI.place(p, diff_row, Vector2(48, y + 24))
	UI.place(p, UI.label(notes[_t_diff], "typ", 14, Color(UI.INK, 0.6)), Vector2(48, y + 80))
	y = 252
	var counts := [1, 2, 3, 5, 7]
	UI.place(p, UI.label("Bots", "cap", 14, UI.RUST), Vector2(48, y))
	var bot_row := _choice_row(counts.map(func(n): return str(n)), counts.find(_t_bots), 90,
		func(i): _t_bots = counts[i]; _show_training())
	UI.place(p, bot_row, Vector2(48, y + 24))
	y = 330
	var times := [3, 5, 8, 10]
	UI.place(p, UI.label("Minutes", "cap", 14, UI.RUST), Vector2(48, y))
	var time_row := _choice_row(times.map(func(n): return str(n)), times.find(_t_minutes), 117,
		func(i): _t_minutes = times[i]; _show_training())
	UI.place(p, time_row, Vector2(48, y + 24))
	var go := UI.button("START", "→", "pri", Vector2(300, 60))
	UI.place(p, go, Vector2(252, 424))
	go.pressed.connect(func(): Game.start_training(_t_diff, _t_bots, _t_minutes))
	# the overlay's BACK button shares the bottom row with START
	for c in p.get_children():
		if c is Button and c != go:
			c.custom_minimum_size = Vector2(192, 60)
			c.size = Vector2(192, 60)


## A row of toggle buttons; the chosen one is filled in.
func _choice_row(labels: Array, chosen: int, w: float, on_pick: Callable) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	for i in labels.size():
		var b := UI.button(labels[i], "", "pri" if i == chosen else "out", Vector2(w, 48), 18, true)
		b.pressed.connect(on_pick.bind(i))
		row.add_child(b)
	return row


func _show_profile() -> void:
	var p := _make_overlay("PROFILE")
	UI.place(p, UI.label("YOUR NAME", "lbl", 13, UI.MUTED), Vector2(48, 112))
	_name_in = LineEdit.new()
	_name_in.max_length = Prefs.NAME_MAX
	_name_in.placeholder_text = "Type your name"
	_name_in.text = Prefs.player_name
	_name_in.size = Vector2(504, 72)
	_name_in.add_theme_font_override("font", UI.font("bold"))
	_name_in.add_theme_font_size_override("font_size", 30)
	_name_in.add_theme_color_override("font_color", UI.INK)
	_name_in.add_theme_color_override("font_placeholder_color", Color(UI.INK, 0.3))
	_name_in.add_theme_color_override("caret_color", UI.RUST)
	var field := UI.box(UI.FIELD, UI.RUST, 2)
	field.content_margin_left = 20
	field.content_margin_right = 20
	_name_in.add_theme_stylebox_override("normal", field)
	_name_in.add_theme_stylebox_override("focus", field)
	UI.place(p, _name_in, Vector2(48, 136))
	_name_in.text_submitted.connect(func(_t): _save_profile())
	_name_in.grab_focus.call_deferred()
	_name_in.caret_column = _name_in.text.length()
	_name_msg = UI.label(
		"Shown over your head, in the kill feed and on the\nscoreboard, whichever character you play as.",
		"typ", 15, Color(UI.INK, 0.7))
	UI.place(p, _name_msg, Vector2(48, 222))
	var save := UI.button("SAVE PROFILE", "ENTER", "pri", Vector2(504, 64))
	UI.place(p, save, Vector2(48, 340))
	save.pressed.connect(_save_profile)


func _save_profile() -> void:
	if _name_in == null:
		return
	var n := Prefs.clean_name(_name_in.text)
	if n == "":
		_name_msg.text = "Type a name first."
		_name_msg.add_theme_color_override("font_color", UI.RUST)
		return
	Prefs.player_name = n
	Prefs.save()
	var then := _after_profile
	_close_overlay()
	_refresh_chip()
	if then.is_valid():
		then.call()


func _show_settings() -> void:
	var p := _make_overlay("SETTINGS")
	Prefs.build_rows(p, Vector2(48, 116), _show_settings)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_close_overlay()
