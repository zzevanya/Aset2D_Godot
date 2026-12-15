extends Control

const MAIN_SCENE := "res://world.tscn"
const TEKS_PETUNJUK := """Jelajahi peta, temukan gulungan kertas, dan jawab pertanyaan sejarah di dalamnya.

• Kamu punya 3 nyawa. Setiap jawaban salah mengurangi 1 nyawa.
• Setiap jawaban benar memberi koin sebagai skor.
• Di akhir permainan, kamu mendapat penilaian sesuai jumlah soal yang berhasil dijawab."""

# Isi lewat Inspector node root dengan gambar gulungan
@export var gambar_gulungan: Texture2D

const UKURAN_GULUNGAN := Vector2(480, 600)
const WARNA_TEKS := Color("4a2a12")

@onready var btn_mulai: BaseButton = $Papan/BtnMulai
@onready var btn_petunjuk: BaseButton = $Papan/BtnPetunjuk
@onready var btn_pengaturan: BaseButton = $Papan/BtnPengaturan
@onready var btn_keluar: BaseButton = $Papan/BtnKeluar

var lapisan_popup: CanvasLayer
var popup_pengaturan: Control
var popup_petunjuk: Control
var kertas_petunjuk: Control


func _ready() -> void:
	# Pop-up diletakkan di layer sendiri agar selalu tampil di atas menu
	lapisan_popup = CanvasLayer.new()
	lapisan_popup.layer = 10
	add_child(lapisan_popup)

	popup_pengaturan = _buat_popup("PENGATURAN", _isi_pengaturan())
	popup_petunjuk = _buat_popup_gulungan()

	btn_mulai.pressed.connect(func(): get_tree().change_scene_to_file(MAIN_SCENE))
	btn_pengaturan.pressed.connect(func(): popup_pengaturan.show())
	btn_petunjuk.pressed.connect(_buka_petunjuk)
	btn_keluar.pressed.connect(func(): get_tree().quit())

	for tombol in [btn_mulai, btn_petunjuk, btn_pengaturan, btn_keluar]:
		_beri_efek_hover(tombol)
		_animasi_logo()


func _beri_efek_hover(tombol: BaseButton) -> void:
	tombol.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tombol.mouse_entered.connect(func(): tombol.modulate = Color(1.2, 1.2, 1.2))
	tombol.mouse_exited.connect(func(): tombol.modulate = Color.WHITE)


func _buat_popup(judul: String, isi: Control) -> Control:
	# Lapisan gelap ini juga mencegah tombol di belakangnya terklik
	var gelap := ColorRect.new()
	gelap.color = Color(0, 0, 0, 0.65)
	gelap.hide()
	lapisan_popup.add_child(gelap)
	gelap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var tengah := CenterContainer.new()
	gelap.add_child(tengah)
	tengah.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(520, 0)
	tengah.add_child(panel)

	var margin := MarginContainer.new()
	for sisi in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + sisi, 24)
	panel.add_child(margin)

	var kolom := VBoxContainer.new()
	kolom.add_theme_constant_override("separation", 20)
	margin.add_child(kolom)

	var label := Label.new()
	label.text = judul
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 32)
	kolom.add_child(label)
	kolom.add_child(isi)

	var tutup := Button.new()
	tutup.text = "TUTUP"
	tutup.custom_minimum_size = Vector2(160, 48)
	tutup.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	tutup.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tutup.pressed.connect(func(): gelap.hide())
	kolom.add_child(tutup)
	return gelap


func _isi_pengaturan() -> Control:
	var kolom := VBoxContainer.new()
	kolom.add_theme_constant_override("separation", 12)

	var label := Label.new()
	label.text = "Volume"
	kolom.add_child(label)

	var bus := AudioServer.get_bus_index("Master")
	var slider := HSlider.new()
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = db_to_linear(AudioServer.get_bus_volume_db(bus))
	slider.value_changed.connect(func(nilai: float): AudioServer.set_bus_volume_db(bus, linear_to_db(nilai)))
	kolom.add_child(slider)

	var layar := CheckButton.new()
	layar.text = "Layar penuh"
	layar.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	layar.toggled.connect(func(aktif: bool):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if aktif else DisplayServer.WINDOW_MODE_WINDOWED))
	kolom.add_child(layar)
	return kolom


func _buat_popup_gulungan() -> Control:
	var gelap := ColorRect.new()
	gelap.color = Color(0, 0, 0, 0.65)
	gelap.hide()
	lapisan_popup.add_child(gelap)
	gelap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var tengah := CenterContainer.new()
	gelap.add_child(tengah)
	tengah.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Wadah menjaga posisi tengah, anaknya yang dianimasikan
	var wadah := Control.new()
	wadah.custom_minimum_size = UKURAN_GULUNGAN
	tengah.add_child(wadah)

	kertas_petunjuk = Control.new()
	kertas_petunjuk.size = UKURAN_GULUNGAN
	kertas_petunjuk.pivot_offset = UKURAN_GULUNGAN / 2
	wadah.add_child(kertas_petunjuk)

	if gambar_gulungan:
		var latar := TextureRect.new()
		latar.texture = _pangkas_transparan(gambar_gulungan)
		latar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		kertas_petunjuk.add_child(latar)
		latar.size = UKURAN_GULUNGAN
	else:
		var polos := ColorRect.new()
		polos.color = Color("f5deac")
		kertas_petunjuk.add_child(polos)
		polos.size = UKURAN_GULUNGAN

	var kolom := VBoxContainer.new()
	kolom.add_theme_constant_override("separation", 16)
	kolom.alignment = BoxContainer.ALIGNMENT_CENTER
	kertas_petunjuk.add_child(kolom)
	kolom.position = Vector2(85, 90)
	kolom.size = Vector2(310, 420)

	var judul := Label.new()
	judul.text = "PETUNJUK"
	judul.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	judul.add_theme_color_override("font_color", WARNA_TEKS)
	judul.add_theme_font_size_override("font_size", 28)
	kolom.add_child(judul)

	var isi := Label.new()
	isi.text = TEKS_PETUNJUK
	isi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	isi.custom_minimum_size = Vector2(310, 0)
	isi.add_theme_color_override("font_color", WARNA_TEKS)
	isi.add_theme_font_size_override("font_size", 17)
	kolom.add_child(isi)

	var tutup := Button.new()
	tutup.text = "TUTUP"
	tutup.custom_minimum_size = Vector2(160, 40)
	tutup.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	tutup.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tutup.focus_mode = Control.FOCUS_NONE
	var warna := {"normal": Color("ecd39a"), "hover": Color("f7e4b5"), "pressed": Color("d4b577")}
	for keadaan in warna:
		var gaya := StyleBoxFlat.new()
		gaya.bg_color = warna[keadaan]
		gaya.border_color = Color("6b3f1f")
		gaya.set_border_width_all(2)
		gaya.set_corner_radius_all(4)
		tutup.add_theme_stylebox_override(keadaan, gaya)
	for nama in ["font_color", "font_hover_color", "font_pressed_color"]:
		tutup.add_theme_color_override(nama, WARNA_TEKS)
	tutup.pressed.connect(_tutup_petunjuk)
	kolom.add_child(tutup)
	return gelap


# Membuang ruang transparan di sekeliling gambar
func _pangkas_transparan(tekstur: Texture2D) -> Texture2D:
	var gambar := tekstur.get_image()
	if gambar.is_compressed():
		gambar.decompress()
	var potongan := AtlasTexture.new()
	potongan.atlas = tekstur
	potongan.region = gambar.get_used_rect()
	return potongan


func _buka_petunjuk() -> void:
	popup_petunjuk.modulate.a = 0.0
	kertas_petunjuk.scale = Vector2(0.3, 0.3)
	popup_petunjuk.show()

	var tween := create_tween().set_parallel(true)
	tween.tween_property(popup_petunjuk, "modulate:a", 1.0, 0.2)
	tween.tween_property(kertas_petunjuk, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _tutup_petunjuk() -> void:
	var tween := create_tween().set_parallel(true)
	tween.tween_property(popup_petunjuk, "modulate:a", 0.0, 0.2)
	tween.tween_property(kertas_petunjuk, "scale", Vector2(0.3, 0.3), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(popup_petunjuk.hide)

func _animasi_logo() -> void:
	var logo: Control = $Logo
	logo.pivot_offset = logo.size / 2  # membesar dari tengah

	var tween := create_tween().set_loops()
	tween.tween_property(logo, "scale", Vector2(1.06, 1.06), 1.0).set_trans(Tween.TRANS_SINE)
	tween.tween_property(logo, "scale", Vector2.ONE, 1.0).set_trans(Tween.TRANS_SINE)
