extends Control

enum Stage { COVER, LOGO, LOADING, ACCOUNT_NOTICE }

const COVER_PATH := "res://assets/cover.png"
const LOGO_PATH := "res://assets/v_logo.png"
const LOADING_PATH := "res://assets/loading_screen.png"
const NEXT_SCENE_PATH := "res://scenes/account_placeholder.tscn"

var stage: Stage = Stage.COVER
var elapsed := 0.0
var loading_started := false
var loading_label: Label
var progress_bar: ProgressBar
var title_label: Label
var subtitle_label: Label
var background: ColorRect
var artwork: TextureRect

func _ready() -> void:
	_build_ui()
	_show_stage(Stage.COVER)

func _process(delta: float) -> void:
	elapsed += delta
	match stage:
		Stage.COVER:
			if elapsed >= 2.4:
				_show_stage(Stage.LOGO)
		Stage.LOGO:
			if elapsed >= 1.8:
				_show_stage(Stage.LOADING)
		Stage.LOADING:
			_update_real_loading()

func _build_ui() -> void:
	background = ColorRect.new()
	background.color = Color(0.025, 0.008, 0.025, 1)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	artwork = TextureRect.new()
	artwork.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	artwork.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	artwork.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(artwork)

	title_label = Label.new()
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 58)
	title_label.add_theme_color_override("font_color", Color(1.0, 0.72, 0.22))
	title_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	title_label.position = Vector2(-320, -55)
	title_label.size = Vector2(640, 110)
	add_child(title_label)

	subtitle_label = Label.new()
	subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle_label.add_theme_font_size_override("font_size", 20)
	subtitle_label.add_theme_color_override("font_color", Color(0.92, 0.78, 0.9))
	subtitle_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	subtitle_label.position = Vector2(-320, 48)
	subtitle_label.size = Vector2(640, 44)
	add_child(subtitle_label)

	loading_label = Label.new()
	loading_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	loading_label.add_theme_font_size_override("font_size", 22)
	loading_label.add_theme_color_override("font_color", Color(1, 0.88, 0.72))
	loading_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	loading_label.position.y = -92
	loading_label.size.y = 36
	add_child(loading_label)

	progress_bar = ProgressBar.new()
	progress_bar.min_value = 0
	progress_bar.max_value = 1
	progress_bar.show_percentage = false
	progress_bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	progress_bar.offset_left = 72
	progress_bar.offset_right = -72
	progress_bar.offset_top = -48
	progress_bar.offset_bottom = -28
	progress_bar.add_theme_stylebox_override("fill", _make_bar_style(Color(1.0, 0.22, 0.12)))
	progress_bar.add_theme_stylebox_override("background", _make_bar_style(Color(0.16, 0.08, 0.16)))
	add_child(progress_bar)

func _make_bar_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	return style

func _show_stage(next_stage: Stage) -> void:
	stage = next_stage
	elapsed = 0.0
	artwork.texture = null
	title_label.visible = true
	subtitle_label.visible = true
	loading_label.visible = false
	progress_bar.visible = false

	match stage:
		Stage.COVER:
			_set_art(COVER_PATH)
			title_label.text = "VALTORA"
			subtitle_label.text = "ENTER THE BATTLE"
			background.color = Color(0.08, 0.015, 0.025, 1)
		Stage.LOGO:
			_set_art(LOGO_PATH)
			title_label.text = "V"
			subtitle_label.text = ""
			background.color = Color(0.008, 0.004, 0.015, 1)
		Stage.LOADING:
			_set_art(LOADING_PATH)
			title_label.text = "VALTORA"
			subtitle_label.text = ""
			loading_label.visible = true
			progress_bar.visible = true
			loading_label.text = "LOADING..."
			progress_bar.value = 0
			loading_started = false

func _set_art(path: String) -> void:
	if ResourceLoader.exists(path):
		var resource := load(path)
		if resource is Texture2D:
			artwork.texture = resource

func _update_real_loading() -> void:
	if not loading_started:
		var request_error := ResourceLoader.load_threaded_request(NEXT_SCENE_PATH)
		if request_error != OK:
			loading_label.text = "LOADING RESOURCES..."
			return
		loading_started = true

	var progress: Array = []
	var status := ResourceLoader.load_threaded_get_status(NEXT_SCENE_PATH, progress)
	if progress.size() > 0:
		progress_bar.value = float(progress[0])
		loading_label.text = "LOADING... %d%%" % int(float(progress[0]) * 100.0)

	if status == ResourceLoader.THREAD_LOAD_LOADED:
		loading_label.text = "READY"
		progress_bar.value = 1.0
		# Account and lobby flow will be implemented in the next phase.
		_show_account_notice()
	elif status == ResourceLoader.THREAD_LOAD_FAILED:
		loading_label.text = "RESOURCE LOAD FAILED"

func _show_account_notice() -> void:
	stage = Stage.ACCOUNT_NOTICE
	artwork.texture = null
	background.color = Color(0.025, 0.008, 0.025, 1)
	title_label.text = "VALTORA"
	subtitle_label.text = "STARTUP COMPLETE — ACCOUNT SCREEN IS NEXT"
	loading_label.visible = false
	progress_bar.visible = false
