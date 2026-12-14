extends Node

signal nyawa_berubah(sisa: int)
## Jumlah koin berubah (dipicu efek_koin.gd saat koin sampai di HUD).
signal koin_berubah(jumlah: int)
## Semua gulungan sudah dijawab (benar maupun salah) dan nyawa masih ada.
signal semua_selesai
signal nyawa_habis

const NYAWA_MAKS := 3
const WAKTU_KUIS := 120.0  # detik (2 menit)

var nyawa := NYAWA_MAKS
var total_gulungan := 0
## Gulungan yang sudah dijawab, benar maupun salah (progres level).
var terjawab := 0
var terjawab_benar := 0
var kesalahan := 0
var berakhir := false
## Koin yang sudah terkumpul (1 koin per jawaban benar).
var koin := 0

## Mengembalikan semua state ke awal (dipakai tombol Home / Restart).
func reset() -> void:
	nyawa = NYAWA_MAKS
	total_gulungan = 0
	terjawab = 0
	terjawab_benar = 0
	kesalahan = 0
	berakhir = false
	koin = 0

func mulai_level(jumlah_gulungan: int) -> void:
	reset()
	total_gulungan = jumlah_gulungan
	nyawa_berubah.emit(nyawa)
	koin_berubah.emit(koin)

func tambah_koin(jumlah: int = 1) -> void:
	koin += jumlah
	koin_berubah.emit(koin)

func catat_jawaban(benar: bool) -> void:
	if berakhir:
		return

	# Gulungan yang sudah dijawab selalu terhitung selesai, benar atau salah.
	terjawab += 1
	if benar:
		terjawab_benar += 1
	else:
		kesalahan += 1
		nyawa = maxi(nyawa - 1, 0)
		nyawa_berubah.emit(nyawa)

	if nyawa == 0:
		berakhir = true
		nyawa_habis.emit()
	elif terjawab >= total_gulungan:
		berakhir = true
		semua_selesai.emit()

## Nilai 0-100 = persentase jawaban benar dari seluruh gulungan.
func hitung_nilai() -> int:
	if total_gulungan <= 0:
		return 0
	return roundi(100.0 * terjawab_benar / total_gulungan)

func hitung_bintang() -> int:
	return bintang_dari_nilai(hitung_nilai())

## 0 -> 0 bintang | 20-40 -> 1 | 60-80 -> 2 | 100 -> 3
func bintang_dari_nilai(nilai: int) -> int:
	if nilai >= 100:
		return 3
	if nilai >= 60:
		return 2
	if nilai >= 20:
		return 1
	return 0
