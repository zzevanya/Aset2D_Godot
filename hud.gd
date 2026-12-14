extends CanvasLayer

const TEX_NYAWA := "res://aset/ui/nyawa.png"
const TEX_KOIN := "res://aset/Props_KoinKuno_v2.png"
const TINGGI_IKON := 48.0
const MARGIN := 16
const JARAK := 8.0
## Lebar minimum angka koin (muat ±3 digit) supaya ikon tidak bergeser saat digit bertambah.
const LEBAR_LABEL_KOIN := 72.0
const TEX_PAUSE := "res://aset/UI_Interaksi_Button Pause_Versi 1.png"
const TEX_PLAY := "res://aset/UI_Interaksi_Button Play_Versi 1.png"
const UKURAN_PAUSE := 64.0

@onready var kotak: HBoxContainer = $Nyawa
@onready var slot: Array[TextureRect] = [$Nyawa/Nyawa1, $Nyawa/Nyawa2, $Nyawa/Nyawa3]
@onready var kotak_koin: HBoxContainer = $Koin
@onready var ikon_koin: TextureRect = $Koin/IkonKoin
@onready var label_koin: Label = $Koin/LabelKoin
@onready var tombol_pause: TextureButton = $TombolPause

var _tex_pause: Texture2D
var _tex_play: Texture2D
var _overlay_jeda: ColorRect
var _tween_pause: Tween

var _koin_tampil := 0
var _tween_koin: Tween


func _ready() -> void:
	layer = 10
	add_to_group("hud")  # dicari efek_koin.gd untuk tahu tujuan terbang koin

	var tex := UIUtil.potong(UIUtil.muat(TEX_NYAWA))
	for s in slot:
		if s.texture == null:
			s.texture = tex
		s.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		s.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var rasio := 1.0
		if s.texture:
			rasio = s.texture.get_size().x / s.texture.get_size().y
		s.custom_minimum_size = Vector2(TINGGI_IKON * rasio, TINGGI_IKON)

	kotak.add_theme_constant_override("separation", 8)
	kotak.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, MARGIN)

	_siapkan_koin()
	_siapkan_pause()

	GameState.nyawa_berubah.connect(_perbarui)
	GameState.koin_berubah.connect(_on_koin_berubah)
	_perbarui(GameState.nyawa)
	_set_teks_koin(GameState.koin)
	_koin_tampil = GameState.koin


func _perbarui(sisa: int) -> void:
	for i in slot.size():
		slot[i].modulate = Color.WHITE if i < sisa else Color(0.2, 0.2, 0.25, 0.55)


# ---------------- Pause ----------------

func _siapkan_pause() -> void:
	_tex_pause = UIUtil.potong(UIUtil.muat(TEX_PAUSE))
	_tex_play = UIUtil.potong(UIUtil.muat(TEX_PLAY))

	# Overlay dibuat di sini dan ditaruh di bawah tombol supaya tombol tetap bisa diklik.
	_overlay_jeda = ColorRect.new()
	_overlay_jeda.color = Color(0, 0, 0, 0.4)
	_overlay_jeda.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay_jeda.visible = false
	add_child(_overlay_jeda)
	move_child(_overlay_jeda, 0)
	_overlay_jeda.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var teks := Label.new()
	teks.text = "GAME DIJEDA"
	teks.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	teks.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	teks.add_theme_font_size_override("font_size", 48)
	teks.add_theme_color_override("font_color", Color(1.0, 0.95, 0.8))
	teks.add_theme_color_override("font_outline_color", Color(0.25, 0.14, 0.05))
	teks.add_theme_constant_override("outline_size", 10)
	_overlay_jeda.add_child(teks)
	teks.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	tombol_pause.process_mode = Node.PROCESS_MODE_ALWAYS
	tombol_pause.focus_mode = Control.FOCUS_NONE
	tombol_pause.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tombol_pause.ignore_texture_size = true
	tombol_pause.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	tombol_pause.position = Vector2(MARGIN, MARGIN)
	tombol_pause.size = Vector2(UKURAN_PAUSE, UKURAN_PAUSE)
	tombol_pause.pivot_offset = tombol_pause.size / 2.0
	tombol_pause.texture_normal = _tex_pause

	tombol_pause.pressed.connect(_on_pause_ditekan)
	tombol_pause.mouse_entered.connect(_skala_pause.bind(1.1))
	tombol_pause.mouse_exited.connect(_skala_pause.bind(1.0))
	tombol_pause.button_down.connect(_skala_pause.bind(0.92))
	tombol_pause.button_up.connect(_skala_pause.bind(1.1))


func _on_pause_ditekan() -> void:
	var jeda := not get_tree().paused
	get_tree().paused = jeda
	tombol_pause.texture_normal = _tex_play if jeda else _tex_pause
	_overlay_jeda.visible = jeda


func _skala_pause(skala: float) -> void:
	if _tween_pause:
		_tween_pause.kill()
	_tween_pause = tombol_pause.create_tween()
	_tween_pause.tween_property(tombol_pause, "scale", Vector2.ONE * skala, 0.1)


## Tombol disembunyikan saat kuis terbuka (posisinya sama dengan timer kuis)
## dan setelah level berakhir.
func _process(_delta: float) -> void:
	tombol_pause.visible = not GameState.berakhir \
		and get_tree().get_first_node_in_group("popup_kuis") == null


# ---------------- Koin ----------------

## Penghitung koin ditaruh di atas-tengah layar, sebaris dengan deretan nyawa di kanan atas.
## Urutannya "[ikon] angka". Label diberi lebar minimum supaya ikon tidak bergeser
## saat angkanya bertambah digit.
func _siapkan_koin() -> void:
	var tex := UIUtil.potong(UIUtil.muat(TEX_KOIN))
	if ikon_koin.texture == null:
		ikon_koin.texture = tex
	ikon_koin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ikon_koin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ikon_koin.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST  # pixel art tetap tajam
	var rasio := 1.0
	if ikon_koin.texture:
		rasio = ikon_koin.texture.get_size().x / ikon_koin.texture.get_size().y
	ikon_koin.custom_minimum_size = Vector2(TINGGI_IKON * rasio, TINGGI_IKON)
	ikon_koin.pivot_offset = ikon_koin.custom_minimum_size / 2.0  # supaya "punch" dari tengah

	label_koin.custom_minimum_size = Vector2(LEBAR_LABEL_KOIN, TINGGI_IKON)
	label_koin.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label_koin.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label_koin.add_theme_font_size_override("font_size", 32)
	label_koin.add_theme_color_override("font_color", Color(1.0, 0.95, 0.8))
	label_koin.add_theme_color_override("font_outline_color", Color(0.25, 0.14, 0.05))
	label_koin.add_theme_constant_override("outline_size", 8)

	kotak_koin.add_theme_constant_override("separation", 8)
	# Atas-tengah, margin atas sama dengan deretan nyawa (MARGIN) sehingga sejajar horizontal.
	kotak_koin.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, MARGIN)


## Pusat ikon koin di layar. Dipakai efek_koin.gd sebagai tujuan terbang.
func posisi_ikon_koin() -> Vector2:
	return ikon_koin.get_global_rect().get_center()


func _on_koin_berubah(jumlah: int) -> void:
	_set_teks_koin(jumlah)
	if jumlah > _koin_tampil:
		_punch_ikon()
	_koin_tampil = jumlah


func _set_teks_koin(jumlah: int) -> void:
	label_koin.text = str(jumlah)


## Ikon koin membesar sebentar saat koin baru sampai.
func _punch_ikon() -> void:
	if _tween_koin:
		_tween_koin.kill()
	ikon_koin.scale = Vector2.ONE
	_tween_koin = create_tween()
	_tween_koin.tween_property(ikon_koin, "scale", Vector2(1.35, 1.35), 0.08)
	_tween_koin.tween_property(ikon_koin, "scale", Vector2.ONE, 0.2) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
