# DOKUMENTASI PROJECT GAME PUZZLE

> **Catatan metodologis.** Dokumen ini disusun berdasarkan pemeriksaan working tree repository pada 23 Juli 2026, source code Dart/Flutter, konfigurasi platform, aset, pengujian, README, dan riwayat Git yang tersedia. Fakta dari kode dibedakan dari kesimpulan teknis dan informasi yang perlu dikonfirmasi. Working tree mengandung perubahan yang belum di-commit; perubahan tersebut tidak dapat diatribusikan kepada anggota tertentu melalui Git.

## 1. Identitas Proyek

| Unsur | Keterangan | Dasar Informasi |
| --- | --- | --- |
| Nama proyek | **RN Architect Puzzle Quest** | `pubspec.yaml`, `lib/core/constants/app_constants.dart`, dan `README.md` |
| Jenis game | Game puzzle penyusunan gambar arsitektur | `README.md`; `GameController` pada `lib/features/game/game_controller.dart` |
| Genre | Puzzle gambar berbasis drag-and-drop | `DragTarget<PuzzlePieceModel>` dan `Draggable<PuzzlePieceModel>` pada `lib/features/game/game_screen.dart` |
| Platform | Struktur runner tersedia untuk Android, iOS, Web, Windows, Linux, dan macOS | Folder `android/`, `ios/`, `web/`, `windows/`, `linux/`, dan `macos/` |
| Fokus platform yang terverifikasi saat audit | Web | Perintah `flutter build web` berhasil pada 23 Juli 2026 |
| Tujuan pengembangan | Menyediakan permainan penyusunan potongan gambar bertema arsitektur dengan tingkat kesulitan, skor, koleksi, dan leaderboard | `README.md`, `fallback_puzzles.dart`, `game_controller.dart`, dan `score_service.dart` |
| Lokasi repository | `C:\Users\LENOVO\OneDrive\Documents\Perkuliahan Fani Abdul Rofik\PKL1\rn_architect_puzzle_quest` | Konteks filesystem repository |
| Versi aplikasi | `1.0.0+1` | `pubspec.yaml` dan `settings_screen.dart` |
| Status proyek | Dapat dianalisis, diuji, dan dibangun untuk Web; masih terdapat ketergantungan pada konfigurasi Firebase eksternal serta beberapa komponen yang belum digunakan penuh | Hasil `flutter analyze`, `flutter test`, `flutter build web`; pemeriksaan service dan README |
| Anggota | Fani Abdul Rofik (23312205); Made Dani Ardana (23312208) | Informasi yang diberikan untuk penyusunan dokumentasi |
| Periode pengerjaan | Riwayat Git hanya memperlihatkan dua commit pada 20 Mei 2026. Periode Magang secara lengkap tidak ditemukan | `git log --all --date=iso-strict` |

Sumber yang diperiksa meliputi `README.md`, `pubspec.yaml`, `pubspec.lock`, `firebase.json`, `lib/`, `test/`, `assets/`, konfigurasi seluruh platform, `git log`, `git shortlog`, `git show`, `git status`, serta hasil perintah pengujian dan build.

## 2. Ringkasan Proyek

RN Architect Puzzle Quest merupakan game puzzle gambar bertema arsitektur. Pemain memilih salah satu dari empat tingkat kesulitan, memilih gambar proyek arsitektur, mengingat gambar utuh dalam tahap preview, kemudian menyusun potongan yang diacak dari tray ke papan kosong. Setiap potongan memiliki koordinat baris dan kolom yang benar; potongan hanya dikunci ketika dilepas pada slot yang sesuai. Mekanisme tersebut terdapat pada `PuzzlePieceModel`, `GameController.placePiece()`, `_PuzzleBoard`, `_BoardSlot`, dan `_PieceTray`.

Permainan menyediakan enam data puzzle fallback: Modern House Concept, Warm Interior Studio, Blueprint Master Plan, Facade Elevation, Minimalist Home Lines, dan RN_ARCHITECT Project. Keenam data didefinisikan pada `lib/core/constants/fallback_puzzles.dart` dan mempunyai pasangan gambar PNG di `assets/images/`.

Tujuan pemain adalah menempatkan seluruh potongan dengan benar. Ketika jumlah `correctPlacements` mencapai `pieceCount`, fase berubah menjadi `GamePhase.completed`, timer dihentikan, dan hasil permainan dibentuk. Hasil memuat waktu, jumlah langkah, skor, bintang, hint yang digunakan, akurasi, serta badge. Hasil kemudian disimpan secara lokal dan, apabila Firebase aktif, dikirim ke Cloud Firestore (`game_controller.dart`, `result_screen.dart`, dan `score_service.dart`).

Target pengguna tidak dinyatakan secara eksplisit dalam repository. **Informasi ini tidak dapat dipastikan berdasarkan repository yang tersedia.** Berdasarkan antarmuka dan mekanisme, dapat disimpulkan secara teknis bahwa aplikasi ditujukan bagi pengguna yang ingin memainkan puzzle visual bertema arsitektur, tetapi kelompok usia atau segmen pengguna tidak ditentukan.

## 3. Teknologi yang Digunakan

| Teknologi/Tools | Fungsi dalam Proyek | Bukti File |
| --- | --- | --- |
| Flutter | Framework antarmuka dan aplikasi lintas platform | `pubspec.yaml`, `.metadata`, seluruh file pada `lib/` |
| Dart | Bahasa pemrograman utama | Ekstensi `.dart` pada `lib/` dan `test/` |
| Material 3 | Komponen antarmuka dan tema gelap | `AppTheme.darkTheme` pada `lib/app/theme.dart` |
| Provider | Dependency injection dan state management untuk service serta `SettingsController`/`GameController` | `pubspec.yaml`, `lib/app/app.dart`, `game_screen.dart` |
| go_router | Navigasi berbasis route | `pubspec.yaml`, `lib/app/router.dart` |
| Firebase Core | Inisialisasi project Firebase | `lib/main.dart`, `lib/firebase_options.dart`, `firebase.json` |
| Firebase Authentication | Login akun Google dan identitas UID pengguna | `lib/services/auth_service.dart` |
| Google Sign-In | Pemilihan akun Google pada platform non-Web | `pubspec.yaml`, `AuthService.signInWithGoogle()` |
| Cloud Firestore | Penyimpanan puzzle, skor, progres pengguna, dan statistik akun | `puzzle_service.dart`, `score_service.dart`, `auth_service.dart` |
| Firebase Storage | Service untuk mengambil download URL berdasarkan path | `storage_service.dart`; dependency `firebase_storage` pada `pubspec.yaml` |
| Shared Preferences | Menyimpan onboarding, preferensi audio/haptic, win streak, dan maksimal 100 skor lokal | `local_storage_service.dart` |
| cached_network_image | Memuat dan melakukan cache gambar puzzle dari URL | `architecture_image_view.dart` |
| audioplayers | Memutar efek suara dan musik latar | `sound_service.dart`, `assets/sounds/`, `assets/music/` |
| flutter_animate | Animasi splash, onboarding, kartu, dan leaderboard | Berbagai layar pada `lib/features/`; dependency pada `pubspec.yaml` |
| confetti | Efek visual ketika misi selesai | `lib/features/result/result_screen.dart` |
| Flutter HapticFeedback | Getaran ringan/sedang pada interaksi puzzle | `SoundService.lightImpact()` dan `successImpact()` |
| CustomPainter/CustomClipper | Latar blueprint, ilustrasi fallback, bentuk potongan jigsaw, slot, border, dan shadow | `blueprint_background.dart`, `architecture_image_view.dart` |
| Flutter Test | Unit test mekanisme game, skor, dan kontrak aset | Folder `test/` |
| Gradle/Kotlin | Build runner Android dan integrasi Google Services | `android/app/build.gradle.kts`, `android/settings.gradle.kts`, `MainActivity.kt` |
| CMake/C++ | Runner Windows dan Linux | Folder `windows/` dan `linux/` |
| Xcode/Swift | Runner iOS dan macOS | Folder `ios/` dan `macos/` |
| Git | Version control | Folder `.git/`, hasil `git log` dan `git show` |

## 4. Struktur Folder Proyek

| Folder/File | Fungsi | Keterangan |
| --- | --- | --- |
| `lib/main.dart` | Entry point, inisialisasi Firebase dan service | Jika inisialisasi Firebase gagal, aplikasi menetapkan `firebaseEnabled = false` |
| `lib/app/` | Konfigurasi aplikasi, route, dan tema | Memuat `app.dart`, `router.dart`, dan `theme.dart` |
| `lib/core/constants/` | Konstanta aplikasi, data puzzle fallback, dan konfigurasi tingkat kesulitan | Memuat enam puzzle dan empat difficulty |
| `lib/core/utils/` | Kalkulasi skor dan format waktu | `ScoreCalculator`, `TimeFormatter` |
| `lib/core/widgets/` | Widget reusable serta painter/clipper visual | Termasuk komponen jigsaw dan `ResponsiveContent` |
| `lib/features/auth/` | Layar Google Sign-In dan dialog nama pemain | `login_screen.dart` masih belum tercatat pada commit Git saat audit |
| `lib/features/game/` | Controller state permainan dan antarmuka gameplay | `game_controller.dart`, `game_screen.dart` |
| `lib/features/` lainnya | Splash, onboarding, home, difficulty, pilihan puzzle, hasil, leaderboard, collection, settings | Setiap fitur dipisahkan per folder |
| `lib/models/` | Model puzzle, piece, result, session, score, dan user | `UserModel` belum ditemukan penggunaannya di luar file definisinya |
| `lib/services/` | Authentication, Firebase, penyimpanan, puzzle, skor, audio | `FirebaseService` dan sebagian `StorageService` belum digunakan oleh fitur secara langsung |
| `assets/images/` | Enam gambar puzzle PNG | Sesuai `assetKey` pada fallback puzzle |
| `assets/sounds/` | Tujuh efek suara OGG dan lisensi Kenney CC0 | Lisensi terdokumentasi pada `LICENSE-KENNEY.txt` |
| `assets/music/` | Musik loop `cozy_puzzle.ogg` dan lisensi CC0 | Sumber dan author tercatat pada `LICENSE.txt` |
| `test/` | Delapan test dalam tiga file | Menguji aset, controller game, dan kalkulasi skor |
| `android/`, `ios/`, `web/`, `windows/`, `linux/`, `macos/` | Konfigurasi runner lintas platform | Sebagian besar merupakan struktur platform Flutter |
| `README.md` | Petunjuk penggunaan, Firebase, data, dan troubleshooting | Beberapa bagian tidak sesuai source terkini, terutama anonymous auth dan status audio |
| `pubspec.yaml` | Metadata, dependency, dan registrasi aset | Versi `1.0.0+1`, SDK `^3.10.1` |
| `firebase.json`, `lib/firebase_options.dart`, `android/app/google-services.json` | Konfigurasi project Firebase | Project ID `rn-architect` |

Folder `build/`, `.dart_tool/`, `.gradle/`, dan folder `ephemeral/` merupakan keluaran atau cache tool dan bukan logika utama proyek.

## 5. Arsitektur dan Komponen Game

### 5.1 Struktur aplikasi

Arsitektur aplikasi dapat dikelompokkan menjadi lapisan berikut.

1. **Bootstrap dan dependency injection.** `main.dart` menginisialisasi Firebase dan Shared Preferences, membuat instance service, lalu mengirimkannya ke `RNArchitectPuzzleQuestApp`. `app.dart` mendaftarkan service melalui `MultiProvider`.
2. **Navigasi.** `AppRouter.createRouter()` pada `router.dart` mendefinisikan route splash, login, onboarding, home, difficulty, puzzle selection, game, result, leaderboard, collection, dan settings.
3. **Presentation/features.** Setiap layar ditempatkan dalam `lib/features/`. Widget umum berada pada `lib/core/widgets/`.
4. **State permainan.** `GameController` memperluas `ChangeNotifier` dan mengelola fase, papan, tray, timer, langkah, hint, feedback, serta penyelesaian.
5. **Model data.** `PuzzleModel`, `PuzzlePieceModel`, `ScoreModel`, `GameResultModel`, dan `GameSessionArgs` membawa data antarlapisan dan antarrute.
6. **Service.** `AuthService`, `PuzzleService`, `ScoreService`, `LocalStorageService`, dan `SoundService` menangani integrasi eksternal dan persistensi.

### 5.2 Halaman utama

| Halaman | Peran | Referensi |
| --- | --- | --- |
| Splash | Menampilkan identitas game selama tiga detik dan menentukan login/onboarding/home | `SplashScreen`, `splash_screen.dart` |
| Login | Google Sign-In, validasi nama pemain baru, dan routing setelah login | `LoginScreen`, `_PlayerNameDialog`, `auth_service.dart` |
| Onboarding | Tiga slide pengenalan dan penyimpanan status selesai | `OnboardingScreen`, `LocalStorageService.setOnboardingComplete()` |
| Home | Statistik total skor, best time, completed, current rank, serta menu | `HomeScreen`, `ScoreService.fetchHomeStats()` |
| Difficulty | Pemilihan Easy, Medium, Hard, Expert | `DifficultyScreen`, `MissionCard.difficulty()` |
| Puzzle Selection | Daftar puzzle yang sesuai difficulty dan skor terbaik akun | `PuzzleSelectionScreen`, `PuzzleService.fetchPuzzles()` |
| Game | Papan, tray, HUD, kontrol, dialog, overlay fase, drag-and-drop | `GameScreen`, `GameController` |
| Result | Hasil, confetti, pengiriman skor, dan navigasi lanjutan | `ResultScreen`, `ScoreService.submitResult()` |
| Leaderboard | Menampilkan maksimum 50 skor tertinggi Firestore, fallback lokal | `LeaderboardScreen`, `fetchLeaderboard()` |
| Collection | Galeri status puzzle dan skor terbaik akun | `CollectionScreen`, `fetchCurrentUserScores()` |
| Settings | Toggle sound/music/vibration dan reset seluruh data game | `SettingsScreen`, `SettingsController` |

### 5.3 Komponen visual

`ArchitecturePieceView` menghitung ukuran gambar penuh dari ukuran piece dan grid, lalu menggeser gambar berdasarkan baris/kolom sehingga setiap piece menampilkan potongan gambar yang tepat. `JigsawEdges` menghasilkan arah tonjolan/cekungan secara deterministik. `JigsawPieceClipper`, `JigsawSlotPainter`, `JigsawPieceShadowPainter`, dan `JigsawPieceBorderPainter` menggambar bentuk fisik potongan.

Sumber gambar diprioritaskan oleh `_ArchitectureImageContent`: kandidat aset lokal JPG/JPEG/PNG/WebP diperiksa terlebih dahulu, kemudian URL network, dan terakhir ilustrasi placeholder berbasis `CustomPainter`. Hal ini sedikit berbeda dari urutan yang dijelaskan README; source code terkini menjadi dasar dokumen ini.

## 6. Alur Permainan

1. Aplikasi menjalankan `Firebase.initializeApp()` dan menginisialisasi `LocalStorageService`.
2. Splash tampil selama tiga detik.
3. Jika belum ada akun Google non-anonymous, pengguna diarahkan ke login.
4. Pengguna baru mengisi nama pemain; pengguna lama menggunakan nama yang tersimpan pada dokumen `users/{uid}`.
5. Jika onboarding belum selesai, tiga slide onboarding ditampilkan. Setelah itu pengguna masuk Home.
6. Home mengambil total skor, jumlah penyelesaian, best time, dan rank.
7. Pemain memilih difficulty lalu memilih salah satu puzzle.
8. `GameController.start()` mengosongkan papan, membuat seluruh piece, mengacak tray, dan memulai preview tiga detik.
9. Setelah preview terdapat countdown tiga detik, kemudian fase berubah menjadi `playing`.
10. Pemain menyeret piece dari tray ke slot papan. Sistem memanggil `placePiece()` untuk memvalidasi posisi.
11. Piece benar dikunci; piece salah tetap berada di tray dan menambah `wrongAttempts` serta `moves`.
12. Pemain dapat memakai hint, preview ulang, shuffle tray, pause, atau restart.
13. Ketika seluruh piece benar, fase menjadi `completed` dan route result dibuka.
14. Result menghitung serta menampilkan skor, bintang, badge, waktu, langkah, akurasi, dan hint.
15. `ScoreService.submitResult()` menyimpan skor lokal dan mencoba menyimpan skor, progres, serta statistik ke Firestore.

```mermaid
flowchart TD
    A[Aplikasi Dibuka] --> B[Inisialisasi Firebase dan Local Storage]
    B --> C[Splash]
    C --> D{Sudah Login Google?}
    D -- Tidak --> E[Login Google]
    E --> F{Nama Pemain Sudah Ada?}
    F -- Tidak --> G[Isi Nama Pemain]
    F -- Ya --> H{Onboarding Selesai?}
    G --> H
    D -- Ya --> H
    H -- Tidak --> I[Onboarding]
    H -- Ya --> J[Home]
    I --> J
    J --> K[Pilih Difficulty]
    K --> L[Pilih Puzzle]
    L --> M[Preview dan Countdown]
    M --> N[Susun Piece dengan Drag-and-Drop]
    N --> O{Semua Piece Benar?}
    O -- Tidak --> N
    O -- Ya --> P[Result]
    P --> Q[Simpan Skor Lokal dan Firestore]
    Q --> J
```

## 7. Mekanisme dan Aturan Puzzle

### 7.1 Objek dan interaksi

- Setiap piece direpresentasikan oleh `PuzzlePieceModel` dengan `correctRow`, `correctCol`, posisi saat ini, `isPlaced`, dan `isLocked`.
- Tray menggunakan `Draggable<PuzzlePieceModel>` dan slot menggunakan `DragTarget<PuzzlePieceModel>` pada `game_screen.dart`.
- Papan selalu dimulai kosong. `_resetBoard()` membuat `List<String?>.filled(pieceCount, null)` dan mengacak daftar piece.
- Satu langkah dihitung setiap kali `placePiece()` dipanggil pada piece yang aktif, baik benar maupun salah.

### 7.2 Validasi

Langkah dinyatakan benar hanya jika `piece.correctRow == row && piece.correctCol == col`. Piece benar dipindahkan ke board dan dikunci. Percobaan salah menambah `wrongAttempts` dan memicu efek suara/getaran, tetapi tidak mengisi slot. Implementasi berada pada `GameController.placePiece()`.

### 7.3 Kemenangan dan kegagalan

- **Kemenangan:** `correctPlacements >= pieceCount`; fase berubah menjadi `completed`.
- **Kegagalan waktu:** kode fase `gameOver` tersedia apabila `remainingSeconds <= 0`, tetapi semua difficulty saat ini mengembalikan `timeLimit => null`. Dengan demikian, game over akibat waktu tidak dapat tercapai pada konfigurasi terkini. Status fitur ini adalah **Belum Aktif**.
- Sistem nyawa atau batas percobaan tidak ditemukan. **Informasi nyawa tidak terdapat dalam implementasi.**

### 7.4 Tingkat kesulitan

| Mode | Grid | Piece | Hint | Base Score | Penalti/detik | Penalti/langkah | Batas Waktu |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| Easy | 3×3 | 9 | 3 | 1.000 | 1 | 5 | Tidak ada |
| Medium | 4×4 | 16 | 2 | 2.500 | 2 | 8 | Tidak ada |
| Hard | 5×5 | 25 | 1 | 5.000 | 3 | 12 | Tidak ada |
| Expert | 6×6 | 36 | 1 | 8.000 | 4 | 15 | Tidak ada |

Sumber: `PuzzleDifficultyX` pada `game_difficulty.dart`.

### 7.5 Hint dan preview

`useHint()` memilih piece pertama yang belum terkunci, menyoroti slot selama 650 ms, kemudian menempatkan piece secara otomatis apabila permainan masih aktif. Hint mengurangi `hintsRemaining` dan menambah `usedHints`. `previewLimit` bernilai `null`, sehingga preview ulang tidak dibatasi.

### 7.6 Skor, bintang, dan badge

Rumus pada `ScoreCalculator.calculate()` adalah:

```text
score = baseScore
        - (timeInSeconds × timePenalty)
        - (moves × movePenalty)
        + bonus
```

Bonus terdiri dari 300 poin tanpa hint, 500 poin untuk selesai cepat, dan 300 poin apabila `moves <= pieceCount + gridSize`. Batas cepat: Easy 120 detik, Medium 180 detik, Hard 120 detik, Expert 240 detik. Skor minimum dipotong menjadi nol.

Bintang dihitung terhadap `baseScore + 1100`: rasio minimal 0,8 menghasilkan tiga bintang, minimal 0,5 menghasilkan dua bintang, dan selebihnya satu bintang. Badge dapat berupa `Master Architect`, `Grand Architect`, `Blueprint Commander`, `Project Builder`, atau `Junior Designer`.

### 7.7 Rank akun

`ScoreService._rankName()` menggunakan total skor kumulatif:

- `Apprentice`: kurang dari 3.000;
- `Project Designer`: 3.000–9.999;
- `Senior Builder`: 10.000–29.999;
- `Master Architect`: 30.000–31.999;
- `Grand Architect`: minimal 32.000.

Rentang Master Architect yang hanya 2.000 poin merupakan konsekuensi langsung urutan ambang pada source dan layak dievaluasi, tetapi repository tidak menjelaskan alasan desainnya.

## 8. Daftar Fitur yang Telah Diimplementasikan

| No. | Fitur | Status | Cara Kerja | Bukti Implementasi |
| ---: | --- | --- | --- | --- |
| 1 | Splash screen | Selesai | Animasi dan timer tiga detik | `splash_screen.dart` |
| 2 | Google Sign-In | Sebagian | Popup Web atau `google_sign_in` non-Web | `auth_service.dart`, `login_screen.dart`; aktivasi provider merupakan konfigurasi eksternal |
| 3 | Nama pemain leaderboard | Selesai | Nama 2–24 karakter disimpan ke Firebase Auth dan Firestore | `_PlayerNameDialog`, `updatePlayerName()` |
| 4 | Onboarding tiga slide | Selesai | Status disimpan di Shared Preferences | `onboarding_screen.dart`, `local_storage_service.dart` |
| 5 | Home dan statistik | Selesai | Menampilkan total, best time, completed, rank | `home_screen.dart`, `fetchHomeStats()` |
| 6 | Empat difficulty | Selesai | Grid 3×3 sampai 6×6, hint dan penalti berbeda | `game_difficulty.dart` |
| 7 | Enam puzzle fallback | Selesai | Digunakan bila Firestore kosong/gagal | `fallback_puzzles.dart`, `assets/images/` |
| 8 | Puzzle Firestore | Sebagian | Query puzzle aktif dan urutan; membutuhkan rules/index/data eksternal | `PuzzleService.fetchPuzzles()` |
| 9 | Fallback gambar | Selesai | Aset lokal, network, lalu painter placeholder | `architecture_image_view.dart` |
| 10 | Preview dan countdown | Selesai | Preview 3 detik dan countdown 3 detik | `GameController.start()`, `_tick()`, `_OpeningOverlay` |
| 11 | Drag-and-drop jigsaw | Selesai | Drag tray ke slot dengan bentuk jigsaw | `game_screen.dart`, `architecture_image_view.dart` |
| 12 | Validasi posisi | Selesai | Piece hanya dikunci pada koordinat benar | `GameController.placePiece()` |
| 13 | Timer maju | Selesai | `elapsedSeconds` bertambah selama fase playing | `GameController._tick()` |
| 14 | Game over berbasis timer | Belum Aktif | Cabang kode tersedia, tetapi `timeLimit` semua mode `null` | `game_difficulty.dart`, `game_controller.dart` |
| 15 | Hint otomatis | Selesai | Menyoroti lalu memasang satu piece | `GameController.useHint()` |
| 16 | Preview ulang unlimited | Selesai | `previewLimit` bernilai `null` | `game_difficulty.dart`, `consumePreviewUse()` |
| 17 | Shuffle, pause, restart, exit | Selesai | Kontrol tersedia di game | `_GameControls`, `_PauseOverlay`, dialog konfirmasi |
| 18 | Skor, bintang, badge, akurasi | Selesai | Dihitung saat permainan dan result | `score_calculator.dart`, `buildResult()` |
| 19 | Result dan confetti | Selesai | Menampilkan enam metrik dan navigasi | `result_screen.dart` |
| 20 | Penyimpanan lokal | Selesai | Maksimum 100 skor, preferensi, onboarding, streak | `local_storage_service.dart` |
| 21 | Penyimpanan Firestore | Sebagian | Skor, progres, statistik dengan fallback lokal | `score_service.dart`; bergantung rules dan koneksi |
| 22 | Leaderboard | Selesai | Top 50 Firestore atau skor lokal | `leaderboard_screen.dart`, `fetchLeaderboard()` |
| 23 | Collection | Selesai | Status galeri dari skor akun | `collection_screen.dart`, `fetchCurrentUserScores()` |
| 24 | Sound, music, vibration | Selesai | Efek OGG, musik loop volume 0,22, haptic | `sound_service.dart`, `assets/sounds/`, `assets/music/` |
| 25 | Reset seluruh data game | Sebagian | Menghapus data lokal dan mencoba menghapus skor/progres cloud | `resetAllGameData()`; rules dalam README justru melarang delete |

Komponen responsif juga tersedia melalui `ResponsiveContent` dan batas lebar pada beberapa layar. Status kenyamanan visual pada seluruh ukuran perangkat belum mempunyai widget/golden test.

## 9. Kontribusi Fani Abdul Rofik

### 9.1 Bidang Kerja dalam Proyek Game

Riwayat Git mencatat Fani Abdul Rofik sebagai author dan committer untuk dua commit pada 20 Mei 2026. Commit pertama menambahkan `README.md`; commit kedua menambahkan 187 file awal, termasuk seluruh source Flutter, aset gambar, konfigurasi Firebase, runner platform, dan test. Oleh sebab itu, bidang yang **dapat dibuktikan oleh metadata Git** mencakup dokumentasi awal dan pengenalan baseline repository secara keseluruhan. Metadata Git tidak membuktikan bahwa seluruh isi dibuat sendiri tanpa bantuan; metadata hanya membuktikan akun yang melakukan commit.

### 9.2 Bagian Proyek yang Dikerjakan

| No. | Bagian/Fitur | Bentuk Pekerjaan | File Terkait | Bukti Kontribusi |
| ---: | --- | --- | --- | --- |
| 1 | Dokumentasi awal | Menambahkan README 904 baris | `README.md` | Commit `93c0553` oleh Fani |
| 2 | Baseline aplikasi Flutter | Menambahkan entry point, app, route, tema, model, service, fitur, dan test | `lib/`, `test/` | Commit `e65e3ad` oleh Fani |
| 3 | Konfigurasi lintas platform | Menambahkan runner Android, iOS, Web, Windows, Linux, macOS | Folder platform | Commit `e65e3ad` oleh Fani |
| 4 | Aset gambar awal | Menambahkan enam gambar puzzle PNG | `assets/images/` | Commit `e65e3ad` oleh Fani |
| 5 | Konfigurasi Firebase awal | Menambahkan opsi Firebase dan Google Services | `firebase.json`, `firebase_options.dart`, `google-services.json` | Commit `e65e3ad` oleh Fani |

Perubahan terkini pada autentikasi Google, audio, responsivitas, reset data, dan beberapa layar belum di-commit. Pemilik perubahan tersebut **tidak dapat dipastikan berdasarkan repository yang tersedia**.

### 9.3 Tahapan Pelaksanaan Kerja

Tahapan kronologis yang dapat dibuktikan hanya sebagai berikut:

1. Pada 20 Mei 2026 pukul 23:55:34 +07:00, README awal di-commit.
2. Pada 20 Mei 2026 pukul 23:58:19 +07:00, baseline source code, aset, konfigurasi, dan test di-commit.
3. Working tree kemudian mengalami perubahan, tetapi tidak terdapat commit yang memungkinkan urutan, tanggal, atau pelakunya dipastikan.

Tahap analisis kebutuhan, pembagian perancangan, sesi integrasi, evaluasi pembimbing, dan pengujian manual oleh Fani tidak tercatat dalam Git. **Informasi ini tidak dapat dipastikan berdasarkan repository yang tersedia.**

### 9.4 Hasil Pekerjaan

Hasil yang dapat dihubungkan dengan commit Fani adalah baseline aplikasi Flutter lengkap pada commit `e65e3ad`, dokumentasi Firebase dan gameplay pada commit `93c0553`, enam gambar puzzle, serta tiga file test. Source terkini berkembang lebih lanjut, tetapi perubahan sesudah baseline belum mempunyai author Git.

### 9.5 Kendala yang Dihadapi

Tidak terdapat issue tracker, commit khusus perbaikan bug, atau pesan commit yang menjelaskan kendala Fani. Source baseline mengandung fallback dan `try/catch` untuk kegagalan Firebase/audio, sedangkan README memuat troubleshooting untuk permission, index Firestore, gambar, dan leaderboard. Hal tersebut menunjukkan antisipasi teknis, bukan bukti bahwa Fani secara pribadi mengalami semua kendala tersebut.

**Informasi kendala personal Fani tidak dapat dipastikan berdasarkan repository yang tersedia.**

### 9.6 Cara Mengatasi Kendala

Solusi teknis yang terlihat dalam baseline antara lain fallback puzzle lokal, penyimpanan skor lokal, fallback ilustrasi ketika gambar gagal, serta penanganan exception Firebase/audio. Namun, karena tidak terdapat commit bertahap, hubungan kronologis antara kendala tertentu dan solusi oleh Fani tidak dapat dibuktikan.

## 10. Kontribusi Made Dani Ardana

### 10.1 Bidang Kerja dalam Proyek Game

Tidak ditemukan nama, email, commit, `Co-authored-by`, komentar, metadata aset, atau file dokumentasi yang mengatribusikan pekerjaan kepada Made Dani Ardana. Dengan demikian, bidang visual, UI, konten, level, audio, maupun pekerjaan lainnya tidak boleh ditetapkan sebagai kontribusi Made hanya berdasarkan acuan awal.

**Informasi ini tidak dapat dipastikan berdasarkan repository yang tersedia.**

### 10.2 Bagian Proyek yang Dikerjakan

| No. | Bagian/Fitur | Bentuk Pekerjaan | File Terkait | Bukti Kontribusi |
| ---: | --- | --- | --- | --- |
| 1 | Belum dapat diatribusikan | Repository tidak mencatat commit Made | Seluruh repository | `git shortlog -sne --all` hanya menampilkan Fani |

### 10.3 Tahapan Pelaksanaan Kerja

Urutan pekerjaan Made tidak terdapat dalam commit, dokumentasi, atau metadata file. **Informasi ini tidak dapat dipastikan berdasarkan repository yang tersedia.**

### 10.4 Hasil Pekerjaan

Repository berisi UI bertema blueprint, enam gambar puzzle, painter ilustrasi, animasi, efek suara, dan musik. Akan tetapi, tidak ada bukti yang menetapkan bagian tersebut sebagai hasil kerja Made. Sumber musik dan efek suara justru tercatat sebagai aset pihak ketiga berlisensi CC0 pada `assets/music/LICENSE.txt` dan `assets/sounds/LICENSE-KENNEY.txt`. Sumber enam gambar PNG tidak didokumentasikan.

### 10.5 Kendala yang Dihadapi

Tidak ada bukti repository mengenai kendala yang dialami Made. **Informasi ini tidak dapat dipastikan berdasarkan repository yang tersedia.**

### 10.6 Cara Mengatasi Kendala

Tidak ada riwayat perubahan atau dokumentasi yang dapat menghubungkan Made dengan penyelesaian kendala tertentu. **Informasi ini tidak dapat dipastikan berdasarkan repository yang tersedia.**

## 11. Kolaborasi Kedua Anggota

| Kegiatan Kolaborasi | Peran Fani | Peran Made | Bukti |
| --- | --- | --- | --- |
| Pengembangan repository awal | Author dua commit awal | Tidak tercatat | `git log`, `git shortlog` |
| Integrasi visual dan logika puzzle | Baseline file visual dan logika masuk melalui commit Fani | Tidak dapat dipastikan | Commit `e65e3ad`; tidak ada commit Made |
| Pengujian game | File test masuk melalui commit Fani | Tidak dapat dipastikan | `test/`, commit `e65e3ad` |
| Revisi UI, autentikasi, audio, dan data terbaru | Tidak dapat dipastikan karena belum di-commit | Tidak dapat dipastikan karena belum di-commit | `git status --short`, `git diff --numstat HEAD` |

Repository membuktikan keberadaan komponen yang harus terintegrasi—visual puzzle, logika game, data, dan audio—tetapi tidak membuktikan proses komunikasi atau pembagian kerja antara kedua anggota. Kolaborasi aktual perlu dikonfirmasi melalui catatan kegiatan, laporan harian, atau keterangan pengembang.

## 12. Kontribusi yang Masih Memerlukan Konfirmasi

| Bagian/Fitur | Alasan Belum Dapat Dipastikan | Pertanyaan Konfirmasi |
| --- | --- | --- |
| Konsep dan aturan game | Tidak ada dokumen kebutuhan atau author per fitur | Siapa yang menentukan konsep puzzle papan kosong dan aturan validasinya? |
| Desain UI bertema blueprint | Seluruh baseline di-commit oleh satu akun; tidak ada file desain | Siapa yang merancang warna, layout, dan gaya visual blueprint? |
| Enam gambar puzzle | Tidak ada metadata sumber/lisensi | Siapa yang membuat atau memperoleh keenam gambar, dan apa sumber/lisensinya? |
| Implementasi logika game | Commit awal bersifat monolitik | Siapa yang menulis `GameController` dan mekanisme drag-and-drop? |
| Sistem skor dan rank | Tidak ada commit per fitur | Siapa yang menentukan rumus, bonus, badge, dan ambang rank? |
| Penyusunan level/difficulty | Tidak ada dokumentasi keputusan | Siapa yang menentukan grid, hint, dan penalti tiap mode? |
| Integrasi Firebase | Konfigurasi ada, tetapi aktivitas console tidak tercatat | Siapa yang membuat project Firebase, collection, rules, dan provider? |
| Google Sign-In terbaru | Perubahan belum di-commit | Siapa yang mengimplementasikan dan mengonfigurasi Google Sign-In? |
| Audio terbaru | File belum di-commit; lisensi hanya membuktikan sumber aset | Siapa yang memilih dan mengintegrasikan musik serta efek suara? |
| Responsivitas terbaru | `responsive_content.dart` belum di-commit | Siapa yang melakukan revisi responsivitas desktop/mobile? |
| Pengujian manual | Tidak ada test plan atau berita acara | Siapa yang menguji pada perangkat nyata, browser, dan ukuran layar berbeda? |
| Build/deployment | README menyebut APK, audit hanya memverifikasi Web | Siapa yang melakukan build APK dan apakah aplikasi pernah didistribusikan? |

## 13. Pengujian Game

Pada 23 Juli 2026 dilakukan pengujian aktual terhadap working tree: `flutter analyze` selesai tanpa issue, delapan test lulus, dan `flutter build web` berhasil menghasilkan `build/web`. Pengujian formal UI, integrasi Firebase dengan emulator, dan pengujian perangkat fisik tidak ditemukan.

| No. | Bagian yang Diuji | Skenario | Hasil yang Diharapkan | Bukti/Status |
| ---: | --- | --- | --- | --- |
| 1 | Kontrak aset puzzle | Setiap `assetKey` fallback mempunyai PNG | Seluruh file ada | `test/asset_contract_test.dart`; lulus |
| 2 | Papan awal | Semua difficulty dimulai dari board kosong dan seluruh piece di tray | Board kosong, jumlah piece sesuai | `game_controller_test.dart`; lulus |
| 3 | Validasi drop | Drop salah tidak mengunci; drop benar mengunci | State sesuai aturan | `game_controller_test.dart`; lulus |
| 4 | Timer/preview | Semua difficulty tanpa limit dan preview unlimited | `remainingSeconds == null`, preview tetap dapat dibuka | `game_controller_test.dart`; lulus |
| 5 | Expert | Membentuk grid 6×6 dengan 36 piece | Ukuran sesuai | `game_controller_test.dart`; lulus |
| 6 | Skor minimum | Waktu/langkah ekstrem | Skor nol, minimal satu bintang | `score_calculator_test.dart`; lulus |
| 7 | Run cepat | Hard, 80 detik, moves sebanyak piece, tanpa hint | Tiga bintang dan Master Architect | `score_calculator_test.dart`; lulus |
| 8 | Skor Expert | Expert, 180 detik, satu hint | Skor di atas base Hard dan Grand Architect | `score_calculator_test.dart`; lulus |
| 9 | Analisis statis | Menjalankan `flutter analyze` | Tidak ada error/warning analyzer | Berhasil: “No issues found” |
| 10 | Build Web | Menjalankan `flutter build web` | Bundle Web terbentuk | Berhasil: `build/web` |
| 11 | Autentikasi Firebase nyata | Login Google baru/lama | Akun dan progres dimuat | Tidak ada integration test; perlu verifikasi manual |
| 12 | Responsivitas | Berbagai viewport dan perangkat | Tidak overflow dan layout proporsional | Tidak ada widget/golden test; perlu pengujian manual |
| 13 | Audio/haptic | Toggle dan playback pada perangkat | Efek sesuai setting | Tidak ada automated test |
| 14 | Reset cloud | Hapus skor/progres Firestore | Data akun kembali nol | Tidak ada integration test; rules README melarang delete |

`ios/RunnerTests/RunnerTests.swift` dan `macos/RunnerTests/RunnerTests.swift` merupakan template runner dan tidak berisi pengujian fitur game yang spesifik.

## 14. Status dan Hasil Akhir Proyek

### 14.1 Fitur yang berfungsi berdasarkan source dan test

Gameplay inti, empat difficulty, enam puzzle lokal, drag-and-drop, validasi, hint, preview, shuffle, pause, restart, kalkulasi skor, result, local storage, leaderboard/collection dengan fallback, audio, musik, haptic, Google Sign-In, dan layout responsif telah memiliki implementasi. Delapan automated test lulus dan build Web berhasil.

### 14.2 Bagian yang belum selesai atau perlu diperbaiki

1. `GamePhase.gameOver` dan overlay time-up tidak aktif karena semua `timeLimit` bernilai `null`.
2. `FirebaseService` tidak digunakan di luar file definisinya.
3. `UserModel` tidak digunakan oleh service atau UI.
4. `StorageService` didaftarkan sebagai Provider, tetapi `getDownloadUrl()` tidak dipanggil fitur lain.
5. `PuzzleService.seedFallbackPuzzles()` tersedia tetapi tidak dipanggil.
6. `wrongAttempts` dan `winStreak` dicatat tetapi tidak ditampilkan atau digunakan dalam kalkulasi hasil.
7. Reset cloud mencoba menghapus dokumen, sedangkan rules contoh dalam README menetapkan `allow delete: if false`; sinkronisasi rules dan kode perlu dilakukan.
8. README belum diperbarui untuk Google Sign-In, audio OGG, musik, reset total, dan penghapusan halaman About terpisah.
9. String “â€¢” pada beberapa layar menunjukkan kemungkinan masalah encoding sumber.
10. Build Android release masih menggunakan debug signing pada `android/app/build.gradle.kts` dan mempunyai komentar TODO untuk application ID/signing produksi.
11. Sumber/lisensi enam gambar puzzle belum terdokumentasi.

### 14.3 Cara menjalankan

Persyaratan yang dapat disimpulkan: Flutter SDK yang kompatibel dengan Dart `^3.10.1`, dependency pada `pubspec.yaml`, dan konfigurasi Firebase untuk fitur online.

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

Perintah build yang didukung struktur proyek antara lain:

```bash
flutter build web
flutter build apk --debug
```

Build Web telah diverifikasi dalam audit. README menyatakan APK debug pernah diverifikasi, tetapi build APK tidak dijalankan ulang dalam audit ini. Dukungan folder runner tidak otomatis membuktikan seluruh fitur Firebase/Google Sign-In telah diuji pada setiap platform.

## 15. Rekomendasi Dokumentasi untuk Laporan Magang

| No. | Screenshot yang Disarankan | Bagian Laporan | Contoh Judul Gambar |
| ---: | --- | --- | --- |
| 1 | Halaman Google Sign-In | Implementasi autentikasi | “Tampilan Login Google RN Architect Puzzle Quest” |
| 2 | Dialog nama pemain baru | Pengelolaan identitas | “Pengisian Nama Pemain untuk Leaderboard” |
| 3 | Tiga slide onboarding | Alur awal aplikasi | “Halaman Pengenalan Mekanisme Permainan” |
| 4 | Home beserta statistik | Antarmuka utama | “Dashboard Skor, Waktu, Progres, dan Rank” |
| 5 | Pemilihan difficulty | Perancangan level | “Pilihan Tingkat Kesulitan Easy–Expert” |
| 6 | Pemilihan puzzle | Konten game | “Daftar Misi Arsitektur” |
| 7 | Preview gambar dan countdown | Alur gameplay | “Tahap Mengingat Desain Sebelum Permainan” |
| 8 | Board kosong dan tray | Mekanisme puzzle | “Papan Puzzle dan Potongan Acak” |
| 9 | Proses drag piece | Interaksi pemain | “Proses Drag-and-Drop Potongan Puzzle” |
| 10 | Feedback benar/salah atau hint | Validasi game | “Validasi Posisi dan Bantuan Hint” |
| 11 | Pause dan kontrol game | Kontrol permainan | “Kontrol Pause, Preview, Shuffle, dan Restart” |
| 12 | Result lengkap | Hasil pekerjaan | “Hasil Misi: Skor, Bintang, Badge, dan Akurasi” |
| 13 | Leaderboard | Penyimpanan online | “Leaderboard Skor Pemain” |
| 14 | Collection | Progres pemain | “Koleksi Puzzle yang Telah Diselesaikan” |
| 15 | Settings | Preferensi | “Pengaturan Audio, Musik, Getaran, dan Reset Data” |
| 16 | Tampilan mobile dan desktop berdampingan | Responsivitas | “Perbandingan Layout pada Dua Ukuran Layar” |
| 17 | Hasil terminal `flutter test` | Pengujian | “Hasil Automated Test Game Puzzle” |
| 18 | Struktur `lib/` di IDE | Arsitektur proyek | “Struktur Modular Source Code Flutter” |

## 16. Bahan Penulisan BAB III Laporan Magang

### 16.1 Bahan Tambahan untuk Bagian Fani Abdul Rofik

#### Bidang Kerja

Berdasarkan metadata Git, praktikan Fani Abdul Rofik tercatat sebagai author dua commit awal repository. Commit tersebut mencakup dokumentasi awal dan baseline aplikasi Flutter yang berisi konfigurasi aplikasi, navigasi, model, service, antarmuka, logika permainan, aset, konfigurasi Firebase, runner lintas platform, dan pengujian. Pernyataan ini menjelaskan bukti version control, bukan memastikan bahwa seluruh pekerjaan substantif dilakukan sendiri tanpa kolaborasi.

#### Pelaksanaan Kerja

Praktikan memasukkan `README.md` ke repository, kemudian memasukkan baseline project yang terdiri atas 187 file. Pada baseline tersebut, aplikasi telah disusun dalam folder `app`, `core`, `features`, `models`, dan `services`. Logika permainan ditempatkan pada `GameController`, sedangkan antarmuka gameplay ditempatkan pada `GameScreen`. Pengujian dipisahkan pada folder `test`. Tahapan sebelum commit dan perubahan setelahnya tidak dapat disusun secara kronologis karena hanya ada dua commit monolitik.

#### Hasil Pekerjaan

Hasil yang tercatat atas akun Git Fani adalah repository awal RN Architect Puzzle Quest beserta dokumentasi, source code Flutter, enam gambar puzzle, integrasi konfigurasi Firebase, dan test. Working tree terkini memiliki fitur tambahan, tetapi belum dapat dimasukkan sebagai kontribusi personal Fani tanpa konfirmasi.

#### Kendala yang Dihadapi

Repository tidak memuat issue atau commit perbaikan yang menyebut kendala personal. Kode memperlihatkan kebutuhan menangani Firebase yang belum aktif, query gagal, gambar tidak tersedia, audio gagal diputar, dan kebutuhan fallback lokal. Kendala aktual yang dialami praktikan perlu dikonfirmasi.

#### Cara Mengatasi Kendala

Solusi teknis dalam baseline mencakup penggunaan fallback puzzle lokal, penyimpanan lokal ketika Firestore gagal, placeholder gambar, serta `try/catch` pada integrasi eksternal. Hubungan solusi tersebut dengan pengalaman praktikan perlu dikonfirmasi karena tidak ada histori commit bertahap.

### 16.2 Bahan Tambahan untuk Bagian Made Dani Ardana

#### Bidang Kerja

Repository tidak menyediakan bukti Git yang dapat menetapkan bidang kerja praktikan Made Dani Ardana. Jika Made menangani visual, UI, aset, atau konten, bukti tersebut perlu dilengkapi melalui file desain, catatan kegiatan, atau pernyataan kedua pengembang.

#### Pelaksanaan Kerja

Source code memperlihatkan proses teknis penyusunan tema blueprint, komponen panel, tombol, background, ilustrasi, potongan jigsaw, animasi, gambar puzzle, dan audio. Namun, tidak ada metadata yang menghubungkan tahapan tersebut dengan Made. Narasi pelaksanaan Made belum dapat ditulis sebagai fakta.

#### Hasil Pekerjaan

Hasil visual yang terdapat di repository meliputi tema warna navy/cyan/gold, enam gambar puzzle, ilustrasi fallback, animasi, layout responsif, efek suara, dan musik. Kepemilikan pekerjaan visual dan pemilihan aset masih perlu dikonfirmasi. Musik dan sound berasal dari sumber CC0 yang tercatat dalam file lisensi, sehingga tidak boleh disebut dibuat oleh Made tanpa bukti tambahan.

#### Kendala yang Dihadapi

Tidak ditemukan issue, TODO, commit, atau komentar yang mengaitkan kendala UI/aset dengan Made. Informasi ini perlu diperoleh dari catatan Magang atau wawancara pengembang.

#### Cara Mengatasi Kendala

Repository menunjukkan solusi visual berupa `ResponsiveContent`, pembatas ukuran overlay, fallback gambar, pemotongan jigsaw dengan `CustomClipper`, serta komponen reusable. Akan tetapi, siapa yang menerapkan solusi tersebut tidak dapat ditentukan dari Git terkini.

## 17. Bahan Pembaruan BAB IV

### Simpulan

Project menghasilkan game puzzle arsitektur berbasis Flutter dengan gameplay penyusunan potongan gambar dari tray ke papan kosong. Aplikasi memiliki difficulty 3×3 sampai 6×6, sistem skor dan progres, Google Sign-In, penyimpanan lokal/Firestore, leaderboard, collection, audio, musik, serta antarmuka responsif. Working tree lulus analisis statis, delapan automated test, dan build Web.

### Saran

Repository perlu menambah commit yang lebih kecil dan deskriptif, mencatat kontribusi kedua anggota, memperbarui README sesuai autentikasi terkini, menyelaraskan Firestore rules dengan reset cloud, menambah integration/widget test, mendokumentasikan sumber gambar, menyiapkan signing produksi Android, dan menghapus atau mengintegrasikan class yang belum digunakan.

### Hasil kolaborasi

Kolaborasi dua anggota tidak dapat dibuktikan secara rinci oleh Git karena seluruh commit tercatat atas Fani. Bagian ini perlu dilengkapi berdasarkan logbook atau konfirmasi kedua praktikan.

### Kompetensi yang diperoleh

Repository menunjukkan ruang kompetensi Flutter/Dart, state management, navigasi, drag-and-drop, custom painting, persistensi lokal, Firebase, autentikasi Google, audio, responsivitas, testing, dan build Web. Siapa yang memperoleh kompetensi tertentu dan kedalaman keterlibatannya perlu dikonfirmasi per anggota.

### Manfaat bagi perusahaan atau pengguna

Game menggunakan tema dan nama RN_ARCHITECT serta konten arsitektur. Namun, sasaran bisnis, penggunaan resmi oleh CV Sekawan Cipta Kreasindo/RN.Architect, hasil evaluasi perusahaan, dan manfaat terukur tidak terdapat dalam repository. **Informasi ini perlu dikonfirmasi.**

## 18. Daftar Bukti Teknis

| No. | Informasi | File/Folder Sumber | Baris/Fungsi/Class | Tingkat Kepastian |
| ---: | --- | --- | --- | --- |
| 1 | Nama aplikasi | `app_constants.dart`, `pubspec.yaml` | `AppConstants.appName`, `name` | Tinggi |
| 2 | Flutter/Dart sebagai teknologi utama | `pubspec.yaml`, `.metadata` | `environment`, `dependencies` | Tinggi |
| 3 | Firebase diinisialisasi dengan fallback disabled | `lib/main.dart` | `main()` | Tinggi |
| 4 | Google Sign-In | `auth_service.dart` | `signInWithGoogle()` | Tinggi |
| 5 | Nama pemain tersimpan | `auth_service.dart` | `updatePlayerName()`, `_ensureUserDocument()` | Tinggi |
| 6 | Route aplikasi | `router.dart` | `AppRouter.createRouter()` | Tinggi |
| 7 | Empat difficulty | `game_difficulty.dart` | `PuzzleDifficulty`, extension | Tinggi |
| 8 | Enam puzzle fallback | `fallback_puzzles.dart` | `FallbackPuzzles.all` | Tinggi |
| 9 | Board kosong dan tray acak | `game_controller.dart` | `_resetBoard()` | Tinggi |
| 10 | Drag-and-drop | `game_screen.dart` | `Draggable`, `DragTarget` | Tinggi |
| 11 | Validasi koordinat | `game_controller.dart` | `placePiece()` | Tinggi |
| 12 | Hint memasang piece | `game_controller.dart` | `useHint()` | Tinggi |
| 13 | Tidak ada time limit aktif | `game_difficulty.dart` | `timeLimit => null` | Tinggi |
| 14 | Formula skor | `score_calculator.dart` | `ScoreCalculator.calculate()` | Tinggi |
| 15 | Penyimpanan lokal | `local_storage_service.dart` | `addLocalScore()`, getter/setter | Tinggi |
| 16 | Penyimpanan Firestore | `score_service.dart` | `submitResult()`, `_updateUserProgress()`, `_updateUserStats()` | Tinggi |
| 17 | Leaderboard maksimum 50 | `score_service.dart` | `fetchLeaderboard()` | Tinggi |
| 18 | Audio dan musik aktif | `sound_service.dart`, `assets/` | `play()`, `setMusicEnabled()` | Tinggi |
| 19 | Lisensi audio CC0 | `assets/music/LICENSE.txt`, `assets/sounds/LICENSE-KENNEY.txt` | Isi lisensi | Tinggi |
| 20 | Sumber gambar tidak tercatat | `assets/images/` | Tidak ada file lisensi/metadata sumber | Sedang |
| 21 | Responsivitas berbasis max width | `responsive_content.dart`, layar fitur | `ResponsiveContent` | Tinggi |
| 22 | Reset data lokal dan cloud | `score_service.dart` | `resetAllGameData()` | Tinggi |
| 23 | Konflik reset dengan rules contoh | `README.md`, `score_service.dart` | `allow delete: if false` vs batch delete | Tinggi |
| 24 | Delapan test | `test/` | Tiga file test | Tinggi |
| 25 | Test dan build Web berhasil | Output audit 23 Juli 2026 | `flutter test`, `flutter build web` | Tinggi |
| 26 | Dua commit Git milik Fani | `.git/` | Commit `93c0553`, `e65e3ad` | Tinggi |
| 27 | Tidak ada commit Made | `.git/` | `git shortlog -sne --all` | Tinggi |
| 28 | Perubahan terkini belum di-commit | `.git/`, working tree | `git status --short` | Tinggi |
| 29 | Firebase/Storage service tertentu belum dipakai | `firebase_service.dart`, `storage_service.dart` | Pencarian referensi class/method | Tinggi |
| 30 | Tujuan bisnis perusahaan | Tidak ada sumber repository | Tidak tersedia | Rendah |

## 19. Pertanyaan Konfirmasi untuk Kedua Pengembang

1. Kapan periode awal dan akhir pengerjaan game selama kegiatan Magang?
2. Bagaimana pembagian tugas nyata antara Fani Abdul Rofik dan Made Dani Ardana?
3. Apakah kedua commit dilakukan dari satu perangkat/akun bersama, atau memang seluruh baseline di-commit oleh Fani?
4. Siapa yang merancang konsep game, aturan puzzle, difficulty, formula skor, badge, dan rank?
5. Siapa yang membuat desain UI, tema blueprint, layout, serta komponen visual?
6. Siapa yang membuat atau memperoleh enam gambar pada `assets/images/`, dan apa sumber/lisensinya?
7. Siapa yang memilih serta mengintegrasikan efek suara Kenney dan musik MintoDog?
8. Siapa yang membuat dan mengelola project Firebase, collection, security rules, Google provider, serta OAuth/SHA fingerprint?
9. Apakah data anonymous lama perlu dimigrasikan ke akun Google, atau perubahan autentikasi memang dimulai sebagai akun baru?
10. Firestore rules apa yang benar-benar dipublikasikan saat ini, khususnya untuk operasi delete pada reset data?
11. Perangkat, browser, resolusi, dan sistem operasi apa yang digunakan untuk pengujian manual?
12. Apakah build APK/iOS/desktop pernah diuji pada perangkat nyata? Jika ya, siapa yang melakukan dan apa hasilnya?
13. Masukan apa yang diberikan pembimbing lapangan dan perubahan apa yang dilakukan berdasarkan masukan tersebut?
14. Kendala teknis dan nonteknis apa yang benar-benar dialami masing-masing praktikan?
15. Apakah game digunakan atau direncanakan untuk kebutuhan tertentu di CV Sekawan Cipta Kreasindo/RN.Architect?
16. Apakah terdapat file desain eksternal seperti Figma, storyboard, atau catatan level yang belum dimasukkan ke repository?
17. Siapa pemilik perubahan working tree yang belum di-commit saat dokumentasi ini dibuat?

