extends Control

signal waktu_habis

const TEX_TIMER := "res://aset/ui/timer.png"
const LEBAR := 240.0
const WARNA := Color(1.0, 0.95, 0.8)
const WARNA_MEPET := Color(1.0, 0.4, 0.35)

@onready var papan: TextureRect = $Papan
@onready var lbl: Label = $Papan/LblWaktu

var sisa := 0.0
var jalan := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if papan.texture == null:
		papan.texture = UIUtil.potong(UIUtil.muat(TEX_TIMER))
	papan.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	papan.stretch_mode = TextureRect.STRETCH_SCALE
	if papan.texture:
		var rasio := papan.texture.get_size().y / papan.texture.get_size().x
		papan.size = Vector2(LEBAR, LEBAR * rasio)
	else:
		papan.size = Vector2(LEBAR, 80.0)  # cadangan kalau gambar belum ada

	# Angka waktu ditaruh di bagian gelap papan, di kanan jam pasir
	lbl.anchor_left = 0.32
	lbl.anchor_top = 0.54
	lbl.anchor_right = 0.865
	lbl.anchor_bottom = 0.83
	lbl.offset_left = 0
	lbl.offset_top = 0
	lbl.offset_right = 0
	lbl.offset_bottom = 0
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 28)
	set_process(false)

func mulai(detik: float) -> void:
	sisa = detik
	jalan = true
	_tampilkan()
	set_process(true)

func berhenti() -> void:
	jalan = false
	set_process(false)

func _process(delta: float) -> void:
	if not jalan:
		return
	sisa -= delta
	_tampilkan()
	if sisa <= 0.0:
		berhenti()
		waktu_habis.emit()

func _tampilkan() -> void:
	var detik := maxi(ceili(sisa), 0)
	lbl.text = "%02d:%02d" % [floori(detik / 60.0), detik % 60]
	lbl.add_theme_color_override("font_color", WARNA_MEPET if detik <= 10 else WARNA)
