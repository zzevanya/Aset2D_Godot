extends Control

const MAIN_SCENE := "res://world.tscn"
const TEKS_PETUNJUK := """Jelajahi peta, temukan gulungan kertas, dan jawab pertanyaan sejarah di dalamnya.

• Kamu punya 3 nyawa. Setiap jawaban salah mengurangi 1 nyawa.
• Setiap jawaban benar memberi koin sebagai skor.
• Di akhir permainan, kamu mendapat penilaian sesuai jumlah soal yang berhasil dijawab."""

@onready var btn_mulai: BaseButton = $Papan/BtnMulai
@onready var btn_petunjuk: BaseButton = $Papan/BtnPetunjuk
@onready var btn_pengaturan: BaseButton = $Papan/BtnPengaturan
@onready var btn_keluar: BaseButton = $Papan/BtnKeluar

var lapisan_popup: CanvasLayer
var popup_pengaturan: Control
var popup_petunjuk: Control


func _ready() -> void:
	# Pop-up diletakkan di layer sendiri agar selalu tampil di atas menu
	lapisan_popup = CanvasLayer.new()
	lapisan_popup.layer = 10
	add_child(lapisan_popup)

	popup_pengaturan = _buat_popup("PENGATURAN", _isi_pengaturan())
	popup_petunjuk = _buat_popup("PETUNJUK", _isi_petunjuk())

	btn_mulai.pressed.connect(func(): get_tree().change_scene_to_file(MAIN_SCENE))
	btn_pengaturan.pressed.connect(func(): popup_pengaturan.show())
	btn_petunjuk.pressed.connect(func(): popup_petunjuk.show())
	btn_keluar.pressed.connect(func(): get_tree().quit())

	for tombol in [btn_mulai, btn_petunjuk, btn_pengaturan, btn_keluar]:
		_beri_efek_hover(tombol)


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


func _isi_petunjuk() -> Control:
	var label := Label.new()
	label.text = TEKS_PETUNJUK
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(470, 0)
	return label
