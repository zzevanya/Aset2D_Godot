extends CanvasLayer

signal selesai(benar: bool)

const TEX_POPUP: Texture2D = preload("res://aset/Props_PopUp_Kuis_VarianA.png")
const TEX_GULUNGAN: Texture2D = preload("res://aset/Props_GulunganKertas_v3.png")
const TIMER_SCENE: PackedScene = preload("res://timer_kuis.tscn")
const EFEK_KOIN: GDScript = preload("res://efek_koin.gd")

# Letak tiap bagian di dalam PNG (x, y, lebar, tinggi)
const AREA_BATANG_ATAS := Rect2(214, 28, 248, 29)
const AREA_KERTAS := Rect2(214, 57, 248, 255)
const AREA_BATANG_BAWAH := Rect2(214, 312, 248, 30)
const AREA_GULUNGAN := Rect2(87, 106, 504, 165)

const KERTAS_KIRI: float = 33.0
const KERTAS_KANAN: float = 214.0
const JARAK_TEPI: float = 10.0
const TINGGI_TOTAL: float = 29.0 + 255.0 + 30.0

const WARNA_TEKS := Color("4a2c14")
const WARNA_TOMBOL := Color("ecd29b")
const WARNA_TEPI := Color("6b4423")
const WARNA_FOKUS := Color("b8651b")
const WARNA_BENAR := Color("9bc974")
const WARNA_SALAH := Color("e08a7c")

var _skala: float = 2.0
var _lebar: float = 0.0
var _tinggi_kertas: float = 0.0
var _tinggi_batang_atas: float = 0.0
var _tinggi_batang_bawah: float = 0.0
var _tinggi_total: float = 0.0
var _pusat: Vector2 = Vector2.ZERO

var _indeks_benar: int = 0
var _harus_benar: bool = true
var _sibuk: bool = true

var _gelap: ColorRect
var _wadah: Control
var _klip: Control
var _kertas: Control
var _batang_atas: TextureRect
var _batang_bawah: TextureRect
var _gulungan_tutup: TextureRect
var _isi: MarginContainer
var _label_soal: Label
var _label_info: Label
var _tombol: Array[Button] = []
var _timer: Control


func mulai(pertanyaan: String, pilihan: Array[String], indeks_benar: int,
		harus_benar: bool, posisi_awal: Vector2, lebar_awal: float) -> void:
	add_to_group("popup_kuis")  # dipakai hud.gd untuk menyembunyikan tombol pause
	_indeks_benar = indeks_benar
	_harus_benar = harus_benar

	var layar: Vector2 = get_viewport().get_visible_rect().size
	_pusat = layar / 2.0
	_skala = clampf(layar.y * 0.9 / TINGGI_TOTAL, 1.0, 3.0)
	_lebar = AREA_KERTAS.size.x * _skala
	_tinggi_kertas = AREA_KERTAS.size.y * _skala
	_tinggi_batang_atas = AREA_BATANG_ATAS.size.y * _skala
	_tinggi_batang_bawah = AREA_BATANG_BAWAH.size.y * _skala
	_tinggi_total = TINGGI_TOTAL * _skala

	_bangun_ui(pertanyaan, pilihan)
	_animasi_buka(posisi_awal, lebar_awal)


# ---------------- Membangun UI ----------------

func _bangun_ui(pertanyaan: String, pilihan: Array[String]) -> void:
	_gelap = ColorRect.new()
	_gelap.color = Color(0, 0, 0, 0.55)
	_gelap.modulate.a = 0.0
	add_child(_gelap)
	_gelap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_wadah = Control.new()
	_wadah.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_wadah)
	_wadah.size = Vector2(_lebar, _tinggi_total)
	_wadah.position = _pusat - _wadah.size / 2.0

	# "Klip" = jendela yang membuka dari tengah
	_klip = Control.new()
	_klip.clip_contents = true
	_klip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wadah.add_child(_klip)

	_kertas = Control.new()
	_kertas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_klip.add_child(_kertas)
	_kertas.size = Vector2(_lebar, _tinggi_kertas)
	_kertas.add_child(_buat_gambar(AREA_KERTAS, Vector2(_lebar, _tinggi_kertas)))

	_batang_atas = _buat_gambar(AREA_BATANG_ATAS, Vector2(_lebar, _tinggi_batang_atas), TEX_POPUP)
	_batang_bawah = _buat_gambar(AREA_BATANG_BAWAH, Vector2(_lebar, _tinggi_batang_bawah), TEX_POPUP)
	_wadah.add_child(_batang_atas)
	_wadah.add_child(_batang_bawah)

	_bangun_isi(pertanyaan, pilihan)

	_gulungan_tutup = _buat_gambar(AREA_GULUNGAN, Vector2.ONE, TEX_GULUNGAN)
	add_child(_gulungan_tutup)

	_atur_gulung(0.0)
	_batang_atas.modulate.a = 0.0
	_batang_bawah.modulate.a = 0.0
	_isi.modulate.a = 0.0
	_timer = TIMER_SCENE.instantiate()
	add_child(_timer)
	_timer.position = Vector2(16, 0)
	_timer.visible = false
	_timer.waktu_habis.connect(_on_waktu_habis)


func _bangun_isi(pertanyaan: String, pilihan: Array[String]) -> void:
	_isi = MarginContainer.new()
	_isi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kertas.add_child(_isi)
	_isi.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_isi.add_theme_constant_override("margin_left", int((KERTAS_KIRI + JARAK_TEPI) * _skala))
	_isi.add_theme_constant_override("margin_right",
		int((AREA_KERTAS.size.x - KERTAS_KANAN + JARAK_TEPI) * _skala))
	_isi.add_theme_constant_override("margin_top", int(16.0 * _skala))
	_isi.add_theme_constant_override("margin_bottom", int(16.0 * _skala))

	var kotak := VBoxContainer.new()
	kotak.add_theme_constant_override("separation", int(4.0 * _skala))
	_isi.add_child(kotak)

	var ukuran_soal: int = int(round(11.0 * _skala))
	var ukuran_tombol: int = int(round(10.0 * _skala))

	_label_soal = Label.new()
	_label_soal.text = pertanyaan
	_label_soal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label_soal.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label_soal.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label_soal.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_label_soal.add_theme_font_size_override("font_size", ukuran_soal)
	_label_soal.add_theme_color_override("font_color", WARNA_TEKS)
	kotak.add_child(_label_soal)

	for i in pilihan.size():
		var tombol := Button.new()
		tombol.text = "%s.  %s" % [char(65 + i), pilihan[i]]
		tombol.alignment = HORIZONTAL_ALIGNMENT_LEFT
		tombol.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tombol.custom_minimum_size = Vector2(0.0, 15.0 * _skala)
		tombol.focus_mode = Control.FOCUS_NONE
		tombol.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		tombol.add_theme_font_size_override("font_size", ukuran_tombol)
		_gaya_tombol(tombol, WARNA_TOMBOL)
		tombol.pressed.connect(_on_jawab.bind(i))
		kotak.add_child(tombol)
		_tombol.append(tombol)

	_label_info = Label.new()
	_label_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label_info.custom_minimum_size = Vector2(0.0, 12.0 * _skala)
	_label_info.add_theme_font_size_override("font_size", int(round(9.0 * _skala)))
	_label_info.add_theme_color_override("font_color", WARNA_TEKS)
	kotak.add_child(_label_info)


func _buat_gambar(area: Rect2, ukuran: Vector2, tekstur: Texture2D = TEX_POPUP) -> TextureRect:
	var atlas := AtlasTexture.new()
	atlas.atlas = tekstur
	atlas.region = area
	var gambar := TextureRect.new()
	gambar.texture = atlas
	gambar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gambar.stretch_mode = TextureRect.STRETCH_SCALE
	gambar.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	gambar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gambar.size = ukuran
	return gambar


# ---------------- Gaya tombol ----------------

func _buat_style(warna: Color) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = warna
	st.border_color = WARNA_TEPI
	st.set_border_width_all(maxi(2, int(_skala)))
	st.set_corner_radius_all(int(2.0 * _skala))
	st.content_margin_left = 6.0 * _skala
	st.content_margin_right = 6.0 * _skala
	st.content_margin_top = 3.0 * _skala
	st.content_margin_bottom = 3.0 * _skala
	return st


func _gaya_tombol(tombol: Button, warna: Color) -> void:
	tombol.add_theme_stylebox_override("normal", _buat_style(warna))
	tombol.add_theme_stylebox_override("hover", _buat_style(warna.lightened(0.2)))
	tombol.add_theme_stylebox_override("pressed", _buat_style(warna.darkened(0.12)))
	tombol.add_theme_stylebox_override("disabled", _buat_style(warna))

	# Tanpa garis fokus, supaya keempat pilihan tampil seragam
	tombol.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

	for nama in ["font_color", "font_hover_color", "font_pressed_color",
			"font_focus_color", "font_disabled_color"]:
		tombol.add_theme_color_override(nama, WARNA_TEKS)


# ---------------- Animasi ----------------

## u = 0 -> gulungan tertutup, u = 1 -> kertas terbuka penuh
func _atur_gulung(u: float) -> void:
	var tinggi: float = _tinggi_kertas * u
	var tengah: float = _tinggi_total / 2.0
	_klip.position = Vector2(0.0, tengah - tinggi / 2.0)
	_klip.size = Vector2(_lebar, tinggi)
	_kertas.position = Vector2(0.0, (tinggi - _tinggi_kertas) / 2.0)
	_batang_atas.position = Vector2(0.0, tengah - tinggi / 2.0 - _tinggi_batang_atas)
	_batang_bawah.position = Vector2(0.0, tengah + tinggi / 2.0)


func _animasi_buka(posisi_awal: Vector2, lebar_awal: float) -> void:
	var rasio: float = AREA_GULUNGAN.size.y / AREA_GULUNGAN.size.x
	var ukuran_awal := Vector2(lebar_awal, lebar_awal * rasio)
	var lebar_akhir: float = _lebar * 0.8
	var ukuran_akhir := Vector2(lebar_akhir, lebar_akhir * rasio)

	_gulungan_tutup.size = ukuran_awal
	_gulungan_tutup.position = posisi_awal - ukuran_awal / 2.0

	# 1) Gulungan terbang ke tengah layar
	var t1: Tween = create_tween().set_parallel(true)
	t1.tween_property(_gelap, "modulate:a", 1.0, 0.35)
	t1.tween_property(_gulungan_tutup, "position", _pusat - ukuran_akhir / 2.0, 0.45) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t1.tween_property(_gulungan_tutup, "size", ukuran_akhir, 0.45) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await t1.finished

	# 2) Berganti jadi dua batang gulungan
	var t2: Tween = create_tween().set_parallel(true)
	t2.tween_property(_gulungan_tutup, "modulate:a", 0.0, 0.12)
	t2.tween_property(_batang_atas, "modulate:a", 1.0, 0.12)
	t2.tween_property(_batang_bawah, "modulate:a", 1.0, 0.12)
	await t2.finished

	# 3) Kertas terbuka dari tengah
	var t3: Tween = create_tween()
	t3.tween_method(_atur_gulung, 0.0, 1.0, 0.7) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await t3.finished

	# 4) Teks kuis muncul
	var t4: Tween = create_tween()
	t4.tween_property(_isi, "modulate:a", 1.0, 0.25)
	await t4.finished

	_sibuk = false
	_timer.visible = true
	_timer.mulai(GameState.WAKTU_KUIS)


func _animasi_tutup(benar: bool) -> void:
	_sibuk = true
	_timer.visible = false

	# Jawaban benar -> koin muncul di tengah lalu terbang ke HUD
	if benar:
		_lempar_koin()

	# 1) Teks memudar
	var t1: Tween = create_tween()
	t1.tween_property(_isi, "modulate:a", 0.0, 0.2)
	await t1.finished

	# 2) Kertas menggulung ke tengah
	var t2: Tween = create_tween()
	t2.tween_method(_atur_gulung, 1.0, 0.0, 0.6) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await t2.finished

	# 3) Dua batang berganti jadi gulungan tertutup
	var ukuran := Vector2(_lebar * 0.8, _lebar * 0.8 * AREA_GULUNGAN.size.y / AREA_GULUNGAN.size.x)
	_gulungan_tutup.size = ukuran
	_gulungan_tutup.position = _pusat - ukuran / 2.0
	_gulungan_tutup.pivot_offset = ukuran / 2.0
	var t3: Tween = create_tween().set_parallel(true)
	t3.tween_property(_gulungan_tutup, "modulate:a", 1.0, 0.12)
	t3.tween_property(_batang_atas, "modulate:a", 0.0, 0.12)
	t3.tween_property(_batang_bawah, "modulate:a", 0.0, 0.12)
	await t3.finished

	# 4) Gulungan "pop", lalu mengecil, naik, dan hilang
	var t4: Tween = create_tween()
	t4.tween_property(_gulungan_tutup, "scale", Vector2(1.08, 1.08), 0.12)
	t4.set_parallel(true)
	t4.chain().tween_property(_gulungan_tutup, "scale", Vector2(0.4, 0.4), 0.5) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t4.tween_property(_gulungan_tutup, "modulate:a", 0.0, 0.5).set_ease(Tween.EASE_IN)
	t4.tween_property(_gulungan_tutup, "position:y",
			_gulungan_tutup.position.y - 50.0 * _skala / 2.0, 0.5) \
		.set_ease(Tween.EASE_IN)
	t4.tween_property(_gelap, "modulate:a", 0.0, 0.5)
	await t4.finished

	selesai.emit(benar)
	queue_free()


func _getar() -> void:
	var x0: float = _pusat.x - _lebar / 2.0
	var t: Tween = create_tween()
	for d: float in [10.0, -10.0, 7.0, -7.0, 0.0]:
		t.tween_property(_wadah, "position:x", x0 + d * _skala / 2.0, 0.05)


# ---------------- Menjawab ----------------

func _on_jawab(indeks: int) -> void:
	if _sibuk:
		return
	_sibuk = true
	_timer.berhenti()
	_kunci_semua_tombol()

	if indeks == _indeks_benar:
		_gaya_tombol(_tombol[indeks], WARNA_BENAR)
		_label_info.text = "Benar! Hebat!"
		_tutup_setelah_jeda(true)
	else:
		_gaya_tombol(_tombol[indeks], WARNA_SALAH)
		_label_info.text = "Jawaban salah! Nyawa berkurang."
		_getar()
		_tutup_setelah_jeda(false)


func _on_waktu_habis() -> void:
	if _sibuk:
		return
	_sibuk = true
	_kunci_semua_tombol()
	_label_info.text = "Waktu habis! Nyawa berkurang."
	_getar()
	_tutup_setelah_jeda(false)


func _kunci_semua_tombol() -> void:
	for tombol in _tombol:
		tombol.disabled = true


func _tutup_setelah_jeda(benar: bool) -> void:
	await get_tree().create_timer(1.1).timeout
	_animasi_tutup(benar)


## Efek koin dibuat di luar popup (di scene utama) karena popup lebih dulu hilang.
func _lempar_koin() -> void:
	var efek: CanvasLayer = EFEK_KOIN.new()
	get_tree().current_scene.add_child(efek)
	efek.mulai(_pusat)
