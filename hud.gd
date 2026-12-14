extends CanvasLayer

const TEX_NYAWA := "res://aset/ui/nyawa.png"
const TEX_KOIN := "res://aset/Props_KoinKuno_v2.png"
const TINGGI_IKON := 48.0
const MARGIN := 16
const JARAK := 8.0
## Lebar minimum angka koin (muat ±3 digit) supaya ikon tidak bergeser saat digit bertambah.
const LEBAR_LABEL_KOIN := 72.0

@onready var kotak: HBoxContainer = $Nyawa
@onready var slot: Array[TextureRect] = [$Nyawa/Nyawa1, $Nyawa/Nyawa2, $Nyawa/Nyawa3]
@onready var kotak_koin: HBoxContainer = $Koin
@onready var ikon_koin: TextureRect = $Koin/IkonKoin
@onready var label_koin: Label = $Koin/LabelKoin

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

	GameState.nyawa_berubah.connect(_perbarui)
	GameState.koin_berubah.connect(_on_koin_berubah)
	_perbarui(GameState.nyawa)
	_set_teks_koin(GameState.koin)
	_koin_tampil = GameState.koin


func _perbarui(sisa: int) -> void:
	for i in slot.size():
		slot[i].modulate = Color.WHITE if i < sisa else Color(0.2, 0.2, 0.25, 0.55)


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
