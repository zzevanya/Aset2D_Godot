extends Control
## Layar hasil akhir: angka nilai berhitung naik, bintang menyala satu per satu
## dengan efek pop, lalu Roka menampilkan ekspresi sesuai nilai.
## Dipanggil dari world.gd lewat tampil(nilai, jumlah_bintang).

const SCENE_MENU := "res://main_menu.tscn"
const SCENE_LEVEL := "res://world.tscn"
const SCENE_ROKA := "res://roka.tscn"

const DURASI_HITUNG_MAKS := 1.8  # detik untuk berhitung 0 -> 100
const DURASI_POP := 0.35
const JEDA_BINTANG := 0.15

## Nilai contoh kalau scene ini dijalankan sendiri (F6) untuk menguji tampilan.
@export_range(0, 100) var nilai_uji: int = 60

@onready var papan_nilai: TextureRect = $PapanNilai
@onready var bintang: Array[TextureRect] = [
	$PapanNilai/Bintang1, $PapanNilai/Bintang2, $PapanNilai/Bintang3]
@onready var label_nilai: Label = $PapanNilai/LabelNilai
@onready var tombol_home: Button = $PapanNilai/TombolHome
@onready var tombol_restart: Button = $PapanNilai/TombolRestart
@onready var roka: AnimatedSprite2D = $RokaEkspresi

var _nilai_akhir := 0
var _bintang_akhir := 0
var _tween: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # tetap jalan saat game di-pause

	_siapkan_roka()
	for b in bintang:
		b.pivot_offset = b.size / 2.0  # supaya efek pop membesar dari tengah
		b.visible = false
		b.scale = Vector2.ZERO
	label_nilai.text = "0"

	tombol_home.pressed.connect(_on_home)
	tombol_restart.pressed.connect(_on_restart)
	_beri_efek(tombol_home)
	_beri_efek(tombol_restart)

	# Dijalankan langsung dengan F6 -> tampilkan nilai contoh
	if get_tree().current_scene == self:
		tampil.call_deferred(nilai_uji, GameState.bintang_dari_nilai(nilai_uji))


## Nilai 0-100 dan jumlah bintang 0-3.
func tampil(nilai: int, jumlah_bintang: int) -> void:
	_nilai_akhir = clampi(nilai, 0, 100)
	_bintang_akhir = clampi(jumlah_bintang, 0, bintang.size())
	visible = true
	get_tree().paused = true
	_putar_animasi()


# ---------------- Animasi ----------------

func _putar_animasi() -> void:
	if _tween:
		_tween.kill()

	label_nilai.text = "0"
	for b in bintang:
		b.visible = false
		b.scale = Vector2.ZERO
	_mainkan_roka("nilai_biasa")

	_tween = create_tween()

	# 1) Angka berhitung naik dari 0 sampai nilai akhir (Roka: nilai_biasa)
	var durasi: float = maxf(0.5, DURASI_HITUNG_MAKS * _nilai_akhir / 100.0)
	_tween.tween_method(_set_angka, 0.0, float(_nilai_akhir), durasi) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween.tween_interval(0.25)

	# 2) Bintang menyala satu per satu dengan efek pop
	for i in _bintang_akhir:
		var b: TextureRect = bintang[i]
		_tween.tween_callback(b.show)
		_tween.tween_property(b, "scale", Vector2.ONE, DURASI_POP) \
			.from(Vector2.ZERO) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_tween.tween_interval(JEDA_BINTANG)

	# 3) Roka berganti ekspresi sesuai hasil
	_tween.tween_callback(_tampilkan_ekspresi_akhir)


func _set_angka(nilai: float) -> void:
	label_nilai.text = str(roundi(nilai))


func _tampilkan_ekspresi_akhir() -> void:
	# 0-1 bintang -> sedih, 2-3 bintang -> senang
	_mainkan_roka("nilai_senang" if _bintang_akhir >= 2 else "nilai_sedih")


# ---------------- Roka ----------------

## SpriteFrames Roka dipinjam dari roka.tscn (animasi nilai_biasa/senang/sedih),
## jadi tidak perlu disalin manual di editor.
func _siapkan_roka() -> void:
	if roka.sprite_frames != null:
		return
	var paket := load(SCENE_ROKA) as PackedScene
	if paket == null:
		push_warning("roka.tscn tidak ditemukan.")
		return
	var contoh: Node = paket.instantiate()
	var sprite := contoh.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if sprite:
		roka.sprite_frames = sprite.sprite_frames
	contoh.free()


func _mainkan_roka(nama: StringName) -> void:
	if roka.sprite_frames and roka.sprite_frames.has_animation(nama):
		roka.play(nama)
	else:
		push_warning("Animasi Roka '%s' tidak ditemukan." % nama)


# ---------------- Tombol ----------------

## Ikon tombol sudah tergambar di papan, jadi efeknya berupa sorot bulat yang memudar halus.
func _beri_efek(tombol: Button) -> void:
	tombol.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for nama in ["normal", "hover", "pressed", "focus"]:
		tombol.add_theme_stylebox_override(nama, StyleBoxEmpty.new())

	var gaya := StyleBoxFlat.new()
	gaya.bg_color = Color.WHITE
	gaya.set_corner_radius_all(int(tombol.size.x / 2.0))
	var sorot := Panel.new()
	sorot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sorot.add_theme_stylebox_override("panel", gaya)
	sorot.modulate.a = 0.0
	tombol.add_child(sorot)
	sorot.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	tombol.mouse_entered.connect(_ubah_sorot.bind(sorot, Color(1, 1, 1, 0.25)))
	tombol.mouse_exited.connect(_ubah_sorot.bind(sorot, Color(1, 1, 1, 0.0)))
	tombol.button_down.connect(_ubah_sorot.bind(sorot, Color(0, 0, 0, 0.3)))
	tombol.button_up.connect(_ubah_sorot.bind(sorot, Color(1, 1, 1, 0.25)))


func _ubah_sorot(sorot: Panel, warna: Color) -> void:
	sorot.create_tween().tween_property(sorot, "modulate", warna, 0.12)


func _on_home() -> void:
	if not ResourceLoader.exists(SCENE_MENU):
		push_warning("main_menu.tscn tidak ditemukan.")
		return
	GameState.reset()
	get_tree().paused = false
	get_tree().change_scene_to_file(SCENE_MENU)


func _on_restart() -> void:
	GameState.reset()
	get_tree().paused = false
	get_tree().change_scene_to_file(SCENE_LEVEL)
