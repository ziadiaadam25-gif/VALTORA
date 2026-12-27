extends Control

enum Stage { COVER, LOGO, LOADING }

const COVER_PATH := "res://assets/cover.webp"
const LOGO_PATH := "res://assets/v_logo.webp"
const LOADING_PATH := "res://assets/loading_screen.webp"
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
	if stage == Stage.LOADING:
		_update_real_loading()
		return
	elapsed += delta
	if stage == Stage.COVER and elapsed >= 2.4:
		_show_stage(Stage.LOGO)
	elif stage == Stage.LOGO and elapsed >= 1.8:
		_show_stage(Stage.LOADING)

func _build_ui() -> void:
	background = ColorRect.new()
	background.color = Color(0.025, 0.008, 0.02, 1)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	artwork = TextureRect.new()
	artwork.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	artwork.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	artwork.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	artwork.mouse_filter = Control.MOUSE_FILTER_IGNORE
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
	subtitle_label.add_theme_color_override("font_color", Color(0.95, 0.85, 0.9))
	subtitle_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	subtitle_label.position = Vector2(-320, 48)
	subtitle_label.size = Vector2(640, 44)
	add_child(subtitle_label)

	loading_label = Label.new()
	loading_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	loading_label.add_theme_font_size_override("font_size", 22)
	loading_label.add_theme_color_override("font_color", Color(1, 0.9, 0.75))
	loading_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	loading_label.position.y = -92
	loading_label.size.y = 36
	add_child(loading_label)

	progress_bar = ProgressBar.new()
	progress_bar.min_value = 0.0
	progress_bar.max_value = 1.0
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
			title_label.text = ""
			subtitle_label.text = ""
			background.color = Color(0.08, 0.015, 0.025, 1)
		Stage.LOGO:
			_set_art(LOGO_PATH)
			title_label.text = ""
			subtitle_label.text = ""
			background.color = Color(0.008, 0.004, 0.015, 1)
		Stage.LOADING:
			_set_art(LOADING_PATH)
			title_label.text = ""
			subtitle_label.text = ""
			loading_label.visible = true
			progress_bar.visible = true
			loading_label.text = "PREPARING GAME..."
			progress_bar.value = 0.0
			loading_started = false

func _set_art(path: String) -> void:
	if not ResourceLoader.exists(path):
		push_warning("VALTORA startup image is missing: " + path)
		return
	var resource: Resource = load(path)
	if resource is Texture2D:
		artwork.texture = resource
	else:
		push_warning("VALTORA startup image could not be loaded: " + path)

func _update_real_loading() -> void:
	if not loading_started:
		var request_error := ResourceLoader.load_threaded_request(NEXT_SCENE_PATH)
		if request_error != OK:
			loading_label.text = "WAITING FOR RESOURCES..."
			return
		loading_started = true

	var progress: Array = []
	var status := ResourceLoader.load_threaded_get_status(NEXT_SCENE_PATH, progress)
	if not progress.is_empty():
		var amount := clampf(float(progress[0]), 0.0, 1.0)
		progress_bar.value = amount
		loading_label.text = "LOADING... %d%%" % int(amount * 100.0)

	match status:
		ResourceLoader.THREAD_LOAD_LOADED:
			loading_label.text = "READY"
			progress_bar.value = 1.0
			var packed_scene := ResourceLoader.load_threaded_get(NEXT_SCENE_PATH) as PackedScene
			if packed_scene == null:
				loading_label.text = "ACCOUNT SCREEN COULD NOT OPEN"
				push_error("VALTORA: account placeholder did not load as PackedScene.")
				return
			get_tree().change_scene_to_packed(packed_scene)
		ResourceLoader.THREAD_LOAD_FAILED, ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			loading_label.text = "LOAD FAILED — CHECK GAME FILES"
			push_error("VALTORA: failed to load " + NEXT_SCENE_PATH)
