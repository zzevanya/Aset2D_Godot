extends Node

signal nyawa_berubah(sisa: int)
signal semua_benar
signal nyawa_habis

const NYAWA_MAKS := 3
const WAKTU_KUIS := 120.0  # detik (2 menit)

var nyawa := NYAWA_MAKS
var total_gulungan := 0
var terjawab_benar := 0
var kesalahan := 0
var berakhir := false

func mulai_level(jumlah_gulungan: int) -> void:
	nyawa = NYAWA_MAKS
	total_gulungan = jumlah_gulungan
	terjawab_benar = 0
	kesalahan = 0
	berakhir = false
	nyawa_berubah.emit(nyawa)

func catat_jawaban(benar: bool) -> void:
	if berakhir:
		return
	if benar:
		terjawab_benar += 1
		if terjawab_benar >= total_gulungan:
			berakhir = true
			semua_benar.emit()
	else:
		kesalahan += 1
		nyawa = maxi(nyawa - 1, 0)
		nyawa_berubah.emit(nyawa)
		if nyawa == 0:
			berakhir = true
			nyawa_habis.emit()

func hitung_nilai() -> int:
	return maxi(0, 100 - kesalahan * 10)

func hitung_bintang() -> int:
	return clampi(nyawa, 1, 3)
