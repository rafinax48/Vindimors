# VINDIMORS — Karakter & Prolog

## Karakter

| Peran | Nama (usulan) | Sosok | Tujuan | Kesan visual & gaya lawan |
|:--|:--|:--|:--|:--|
| **MC** | *Nyx* | Anak perempuan manusia ber-*hoodie* yang kerasukan | Belum sadar apa yang ia lakukan | Gadis kecil berambut pendek, *hoodie* kebesaran. Wajah datar dan sulit dibaca; saat kerasukan mata menyala dan senyumnya melebar |
| **Boss 1** | *Jenderal Gorvan* | Jenderal kerajaan | Menghentikan pembantaian MC | Besar, zirah berat, pedang dua tangan. Serangan lambat tapi mematikan |
| **Boss 2** | *Pangeran Elric* | Putra Raja dan Ratu, sudah seperti kakak laki-laki bagi MC | Menghentikan MC, masih berharap adiknya bisa kembali | Ramping, lincah. Sering menahan serangan dan memanggil nama MC |
| **Sampingan** | *Arven* | Prajurit kerajaan | Keluar dari ruang bawah tanah | Kehilangan satu kaki, bertumpu pada tombak patah |

## Prolog (main sebagai Arven)

**Tempat:** ruang bawah tanah / penjara kerajaan.
**Suasana:** redup, berantakan, penuh darah dan jasad.
**Gameplay:** jalan tertatih, tanpa lompat dan serang, cahaya hanya dari lentera.

| No | Adegan | Aksi Pemain | Monolog | Suara / Efek |
|:--|:--|:--|:--|:--|
| 1 | Arven sadar di lantai sel | Membuka mata | *"Ini... penjara? Kenapa aku di sini?"* | Tetesan air |
| 2 | Gelap total | Meraba, mencari lentera | *"Aku butuh cahaya."* | Napas berat |
| 3 | Lentera menyala, rekan-rekannya tewas mengenaskan | Menyorot sekitar | *"Tidak... kalian semua..."* | Musik menusuk, lalu hening |
| 4 | Ia jatuh saat berdiri: kakinya tinggal satu | Mencoba berdiri | *"Kakiku...!"* | Layar berguncang |
| 5 | Mengambil tombak patah sebagai tongkat | Ambil tombak | *"Aku harus keluar."* | Ketukan tombak di lantai |
| 6 | **Mini quest:** terdengar rintihan, seorang penghuni tertimpa reruntuhan | Cari barangnya, lalu serahkan | *"Bertahanlah, akan kucarikan."* | Rintihan lirih |
| 7 | Menyusuri lorong: pintu jebol, jasad, bekas cakaran | Berjalan, memeriksa jasad (opsional) | *"Raja... aku harus memperingatkan Raja."* | Samar-samar suara kunyahan |
| 8 | Tangga keluar, pintu besar setengah terbuka | Mendorong pintu | *"Yang Mulia...?"* | Suara kunyahan makin jelas |
| 9 | Ruang takhta: gadis kecil ber-*hoodie* sedang memakan Raja dan Ratu | Tidak bisa bergerak | *"...Nyx?"* | Kunyahan berhenti |
| 10 | Sosok itu menoleh lalu menerjang | Mundur, tapi terlalu lambat | *"Tunggu, jang—"* | Lentera jatuh dan padam |

Layar hitam. Muncul judul **VINDIMORS**.

## Mini Quest — *Permintaan Terakhir* (adegan 6)

**Situasi:** seorang pelayan istana tertimpa pilar. Yang terlihat hanya kepala, dada, dan satu tangan.
**Barang yang dicari:** liontin miliknya yang terlempar.

| Tahap | Yang dilakukan pemain | Dialog |
|:--|:--|:--|
| 1. Dengar | Mengikuti suara rintihan | **Pelayan:** *"Tolong... liontinku... aku tidak bisa melihatnya..."* |
| 2. Cari | Menyorot 3 titik dengan lentera: meja terbalik, genangan darah, sel yang jebol. Liontin ada di sel | **Arven:** *"Pasti di sekitar sini."* |
| 3. Serahkan | Kembali dan memberikan liontin. Pilar bergeser | **Pelayan:** *"Terima kasih... sekarang aku bisa... melihatnya lagi..."* |
| 4. Terungkap | Cahaya lentera turun: tubuhnya tinggal setengah, isi perutnya berceceran. Ia masih berbicara | **Pelayan:** *"Jangan ke atas... yang kecil itu... dia lapar..."* |
| 5. Hening | Tangannya jatuh, liontin terbuka | **Arven:** *"Yang kecil...?"* |

**Catatan:**
- Tubuh bawahnya tertutup pilar sejak awal, supaya pemain mengira ia hanya terjepit.
- Kontrol dikunci sebentar di tahap 4, kamera mendekat pelan, musik dimatikan.
- Flag Godot: `quest_liontin_started`, `liontin_found`, `quest_liontin_done`.