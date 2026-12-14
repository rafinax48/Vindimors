# Changelog & Progress Log — Vindimors

Catatan kronologis setiap perubahan, konfigurasi, dan pencapaian pengembangan proyek **Vindimors**.
> **Instruksi untuk AI Assistant:** Baca file ini bersama `PROJECT_PLAN.md` sebelum menulis kode atau mengubah struktur proyek agar konteks dan standar teknis tetap konsisten.

---

## [0.2.0] - 2026-12-12
### Added (Ditambahkan)
- **Global Autoloads & Audio Bus:**
  - Membuat `scripts/autoload/GameState.gd` (statistik player, `Mode` alur game, poin moralitas `revenge_points`/`mercy_points`, `essence`, `story_flags`, dan *typed signals*).
  - Membuat `scripts/autoload/AudioManager.gd` dan `default_bus_layout.tres` (bus `Master`, `Music`, `SFX`, *crossfade* BGM, serta polifoni SFX).
- **Arsitektur Modular & State Machine:**
  - Membuat kerangka FSM di `scripts/states/State.gd` dan `scripts/states/StateMachine.gd`.
  - Membuat komponen reusable di `scripts/components/` (`HealthComponent.gd`, `Hitbox.gd`, `Hurtbox.gd`).
- **Eksplorasi 2D Platformer & *Game Feel* (*Hollow Knight*-inspired):**
  - Membuat `scenes/player/player.tscn` dan `scripts/player/player.gd` dengan *coyote time*, *variable jump height*, tebasan pedang 4 arah (`attack`), *recoil*, dan **pogo** saat menebas ke bawah di udara.
  - Membuat objek interaktif `scenes/world/breakable_crystal.tscn` (menjatuhkan *Essence* + partikel pecahan) dan `scenes/world/gate_lever.tscn` (membuka gerbang *shortcut* tersimpan di `GameState`).
- **Atmosfer Reruntuhan Gelap & HUD Minimalis (`scenes/world/test_room.tscn`):**
  - Menambahkan `ParallaxBackground` 3 lapis, sorotan cahaya (*god rays*), lentera bercahaya, partikel debu melayang (`CPUParticles2D`), platform gelap ber-tepi biru pucat, serta HUD pojok kiri atas (Soul Orb, HP Bar, *Essence*, *Vindicta/Mercy*).
- **Sistem Dialog Bercabang & NPC:**
  - Membuat `scenes/ui/dialogue_box.tscn`, `scripts/ui/dialogue_box.gd` (efek *typewriter*, pilihan moralitas, navigasi keyboard/gamepad), `scenes/enemies/npc_greybox.tscn`, dan data dialog `assets/dialogue/guard_intro.json`.
- **Battle Arena ala *Undertale* (Vertical Slice Lengkap):**
  - Membuat `scenes/battle/battle_scene.tscn`, `scenes/battle/soul.tscn`, dan `scenes/battle/projectile.tscn` dengan aksi `FIGHT`, `ACT`, `ITEM`, `MERCY`, fase menghindar proyektil di kotak arena, serta hasil pertarungan yang langsung memengaruhi status dunia di `test_room.tscn`.

### Changed (Diubah)
- **Konfigurasi `project.godot`:** Menyetel `window/stretch/aspect="keep"`, mendaftarkan Autoload `GameState` & `AudioManager`, serta menambahkan *InputMap* (`move_left`, `move_right`, `move_up`, `move_down`, `jump`, `interact`, `attack`).
- **Verifikasi:** Seluruh 42 file proyek, 16 skrip GDScript 2.0, bus audio, dan uji jalan *headless* + desktop pada Godot 4.7.2 (`gl_compatibility`) lolos tanpa error.

### Next Immediate Step (Langkah Berikutnya)
- Membuat **Main Menu** (`scenes/ui/main_menu.tscn`) dan **Pause Menu** lengkap dengan tombol *Start*, *Settings* (slider volume `Music`/`SFX`), dan *Quit*.
- Memasang aset visual (sprite/tileset) dan audio (BGM/SFX) secara bertahap untuk menggantikan *placeholder* greybox.
- Menambahkan ruangan kedua atau transisi antar-area (*door/portal*) menggunakan `GameState.spawn_point_name`.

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