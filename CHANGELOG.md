# Changelog & Progress Log — Vindimors

Catatan kronologis setiap perubahan, konfigurasi, dan pencapaian pengembangan proyek **Vindimors**.
> **Instruksi untuk AI Assistant:** Baca file ini bersama `PROJECT_PLAN.md` sebelum menulis kode atau mengubah struktur proyek agar konteks dan standar teknis tetap konsisten.

---

## [0.1.0] - 2026-12-10
### Added (Ditambahkan)
- **Inisialisasi Repositori GitHub:** Membuat repositori private `rafinax48/Vindimors` sebagai wadah pengembangan proyek tugas akhir semester 5 (Mata Kuliah Teknik Multimedia, Prodi Informatika, Universitas Ahmad Dahlan).
- **Konfigurasi `.gitignore`:** Menambahkan aturan pengabaian khusus Godot 4 (`.godot/`, `*.translation`, `.mono/`) serta mengecualikan direktori lokal `.agent/` dan `skills-lock.json`.
- **Integrasi Agent Skills:** Memasang `awesome-gamedev-agent-skills` (paket `router` dan `godot`) ke direktori lokal `.agent/skills/` untuk memandu pembuatan skrip GDScript 2.0 yang valid.
- **Inisialisasi Proyek Godot 4.7.2:** Membuat file `project.godot` di dalam direktori utama dengan renderer `gl_compatibility` (dioptimalkan untuk performa ringan).

### Next Immediate Step (Langkah Berikutnya)
- Membuat struktur direktori standar (`assets/`, `scenes/`, `scripts/`) lengkap dengan `.gitkeep`.
- Mengatur resolusi layar 2D (`640x360`, stretch mode `canvas_items`, aspect `keep`) di `project.godot`.
- Membuat *Autoload* `GameState.gd` dan *scene* ruangan dasar (`greyboxing` tanpa aset karakter).