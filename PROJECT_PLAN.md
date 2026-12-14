# Project Context & Architectural Plan — Vindimors

Dokumen ini menjadi sumber kebenaran utama (*Single Source of Truth*) mengenai konsep, batasan teknis, arsitektur kode, dan tahapan pengerjaan game **Vindimors**.

---

## 1. Identitas & Konteks Proyek
- **Judul Game:** Vindimors (gabungan kata Latin *Vindicta* [pembalasan dendam] dan *Mors* [kematian]).
- **Tujuan:** Proyek Tugas Kuliah Semester 5 — Mata Kuliah Teknik Multimedia, Program Studi Informatika, Universitas Ahmad Dahlan (UAD).
- **Genre & Tema:** 2D Dark Revenge RPG. Menggabungkan atmosfer gelap/reruntuhan ala *Hollow Knight* dengan mekanisme dialog, moralitas balas dendam, dan sistem pertarungan khas *Undertale*.
- **Target Pengerjaan:** Cepat, efisien, dan fungsional (*Vertical Slice* lengkap: eksplorasi -> dialog -> pertarungan -> hasil). Menggunakan aset eksternal gratis/placeholder terlebih dahulu agar fokus pada arsitektur dan logika game.

## 2. Spesifikasi Lingkungan & Standar Teknis (Wajib Dipatuhi AI)
- **Game Engine:** Godot Engine 4.7.2 (Standard Edition — GDScript 2.0).
- **Renderer:** `gl_compatibility` (wajib dipertahankan agar ringan di GPU terintegrasi AMD Radeon & RAM 8GB).
- **Resolusi Viewport:** `640 x 360` (Aspect Ratio 16:9), Stretch Mode: `canvas_items`, Stretch Aspect: `keep`.
- **Standar Kode GDScript 2.0:**
  - Selalu gunakan *static typing* (contoh: `var speed: float = 120.0`, `func take_damage(amount: int) -> void:`).
  - Gunakan `@export` untuk variabel yang perlu diatur di Inspector dan `@onready` untuk referensi node.
  - Gunakan *Typed Signals* (`signal health_changed(new_hp: int)`) untuk komunikasi antar-komponen agar tidak terjadi ketergantungan kaku (*tight coupling*).
- **Standar UI & Interaksi (Gaya Gotik ala *Hollow Knight*):**
  - Semua dialog, monolog, prompt interaksi, pilihan menu, dan pesan sistem **wajib** memakai estetika gotik minimalis: tanpa bingkai kotak kaku/tebal, gunakan pita gelap transparan bergradasi lembut, ornamen sulur/filigree putih simetris (`assets/sprites/ui/dialogue_ornament_top.svg` & `dialogue_ornament_bottom.svg`), tipografi serif klasik (`Georgia` / `Palatino Linotype` / `Times New Roman`), transisi *fade* halus, serta aksen pilihan `✦` berlatar transparan.
  - Posisi *message bar* dialog berada di bagian atas layar agar tidak menutupi karakter, NPC, atau teks petunjuk di bagian bawah.

## 3. Struktur Direktori Proyek
```text
Vindimors/
├── .agent/                 # (Lokal/Ignored) Agent skills untuk Godot 4
├── assets/
│   ├── audio/              # BGM dan SFX (.wav / .ogg)
│   ├── fonts/              # Font retro/gothic untuk UI & dialog
│   └── sprites/            # Sprite karakter, musuh, tileset, efek
├── scenes/
│   ├── battle/             # Arena pertarungan, UI aksi, proyektil
│   ├── enemies/            # Scene musuh
│   ├── player/             # Scene karakter utama
│   ├── ui/                 # HUD, kotak dialog, menu utama
│   └── world/              # Ruangan/level eksplorasi
├── scripts/
│   ├── autoload/           # Global Singleton (GameState.gd, AudioManager.gd)
│   ├── components/         # Komponen modular (Hitbox, Hurtbox, HealthComponent)
│   └── states/             # Implementasi Finite State Machine (State.gd, StateMachine.gd)
├── CHANGELOG.md            # Log progres dan perubahan versi
├── PROJECT_PLAN.md         # Dokumen rancangan ini
└── project.godot           # Konfigurasi utama Godot 4