# HybridMusicApp

Aplikasi muzik hibrid (fail tempatan + streaming) untuk iPhone 11 Pro Max dibina dengan SwiftUI dan arsitektur MVVM.

## 📱 Ciri-ciri Utama

- **Library Tempatan** - Imbas dan main lagu dari library muzik peranti (MPMediaQuery)
- **Streaming** - Akses katalog muzik streaming (mock untuk simulator)
- **Senarai Main** - Cipta, edit, padam, dan kelola senarai main dengan persistens
- **Carian Seragam** - Cari serentak library tempatan dan streaming dengan debounce
- **Pemutar Penuh** - NowPlayingView dengan artwork, progress bar, kawalan
- **Mini Player** - Bar pemutaran persisten di bahagian bawah
- **Latar Belakang** - Pemutaran audio berterusan di latar belakang
- **Simulator Ready** - Data tiruan lengkap untuk pembangunan tanpa peranti fizikal

## 🏗️ Arsitektur

```
HybridMusicApp/
├── HybridMusicAppApp.swift          # Titik masuk + DI
├── ContentView.swift                # TabView utama + MiniPlayer
├── Core/
│   ├── Models/                      # Track, Album, Artist, Playlist, PlaybackState
│   ├── Protocols/                   # AudioPlayerProtocol, LibraryScannerProtocol, StreamingServiceProtocol
│   ├── Services/                    # AudioPlayerService, LibraryScannerService, StreamingService, PersistenceService, NetworkMonitor
│   └── Extensions/                  # TimeInterval+Formatting, URL+AudioExtensions
├── Features/
│   ├── Library/                     # LibraryView, TracksListView, AlbumsGridView, ArtistsListView
│   ├── NowPlaying/                  # NowPlayingView, MiniPlayerView, PlaybackControlsView, ProgressBarView
│   ├── Playlists/                   # PlaylistsView, PlaylistDetailView, CreatePlaylistView, AddToPlaylistSheet
│   ├── Search/                      # SearchView, SearchResultsView
│   └── Streaming/                   # StreamingBrowseView, LoginView
├── Shared/
│   ├── Components/                  # LoadingView, ErrorView, EmptyStateView, ImageCache
│   └── Utilities/                   # HapticsManager, Logger
└── Resources/
    ├── PreviewContent/MockData.swift # Data tiruan untuk previews
    └── Info.plist                    # Konfigurasi aplikasi
```

## 🛠️ Teknologi

- **SwiftUI** - UI framework moden
- **MVVM** - Pola arsitektur dengan `@ObservableObject` ViewModels
- **Protocol-First** - Semua servis di belakang protocol untuk kemudahan testing/mocking
- **AVFoundation** - `AVPlayer`, `AVAudioSession` untuk pemutaran audio
- **MediaPlayer** - `MPMediaQuery` untuk akses library tempatan
- **Network** - `NWPathMonitor` untuk pemantauan sambungan
- **UserDefaults** - Persistens senarai main & carian terkini
- **OSLog** - Log terstruktur untuk debug

## 📋 Prasyarat

- macOS 14+ (Sonoma)
- Xcode 15+
- iOS 17+ deployment target
- **Tiada akaun Apple Developer diperlukan** untuk pembangunan simulator

## 🚀 Persediaan Projek Xcode

### 1. Cipta Projek Baru di Xcode

```
File → New → Project → iOS → App
- Product Name: HybridMusicApp
- Interface: SwiftUI
- Language: Swift
- Minimum Deployments: iOS 17.0
- Use Core Data: Tidak
- Include Tests: Ya
```

### 2. Tambah Fail ke Projek

Larik semua fail `.swift` dari folder `HybridMusicApp/` ke Navigator Xcode.
Pastikan **Target Membership** diaktifkan untuk `HybridMusicApp`.

### 3. Konfigurasi Info.plist

Salin kandungan `Resources/Info.plist` ke `Info.plist` projek Xcode, atau:
- Tambah `NSAppleMusicUsageDescription` (String) - "Aplikasi ini memerlukan akses ke library muzik anda..."
- Tambah `UIBackgroundModes` (Array) → Item 0: `audio`

### 4. Tambah Fail Audio Uji (Untuk Simulator)

1. Cipta folder `Resources/Audio/` dalam projek
2. Tambah 3-4 fail `.mp3`/`m4a` pendek (10-30 saat)
3. Namakan: `test-audio-1.mp3`, `test-audio-2.mp3`, etc.
4. Pastikan **Target Membership: HybridMusicApp** dicentang

### 5. Bina & Jalankan

- Pilih simulator **iPhone 11 Pro Max** (atau mana-mana iOS 17+)
- Tekan `⌘+R` untuk bina dan jalankan

## 🧪 Pengujian Simulator

| Fasa | Apa diuji | Cara |
|------|-----------|------|
| **1** | Main/jeda/seek, MiniPlayer, audio latar belakang | Tap lagu dari library tiruan |
| **2** | Navigasi tab, tap lagu → NowPlaying, artwork | Jelajahi LibraryView |
| **3** | Cipta senarai main, tambah/buang lagu, persistens | Gunakan PlaylistsView |
| **4** | Carian menapis lagu, debounce 300ms, butang clear | Gunakan SearchView |
| **5** | Log masuk mock, main streaming, tukar sumber | Gunakan StreamingBrowseView |
| **6** | Penangapan ralat, aksesibiliti, mod gelap | Matikan rangka, VoiceOver |

## 📦 Data Tiruan (MockData.swift)

- **5 Lagu Tempatan** - Dengan URL fail bundel
- **5 Lagu Streaming** - Menggunakan aliran ujian Apple HLS
- **4 Album** - Dengan artwork placeholder
- **4 Artis** - Dengan genre & statistik
- **4 Senarai Main** - Termasuk senarai pintar "Lagu Baru"
- **1 Pengguna** - Langganan premium

## 🔑 Servis Tiruan untuk Previews

Setiap servis mempunyai implementasi tiruan yang mematuhi protocol:
- `MockAudioPlayerService` - Simulasi pemutaran dengan timer
- `MockLibraryScannerService` - Mengembalikan data tempatan tiruan
- `MockStreamingService` - Log masuk instan, data streaming tiruan
- `MockPersistenceService` - Penyimpanan dalam memori

Guna `.withMockEnvironment()` pada View untuk preview.

## 🎨 Pemilihan Warna & Tema

- **Warna Utama**: Pink (`Color.pink`) - konsisten dengan tema muzik Apple
- **Sokongan Mod Gelap** - Semua warna menggunakan warna sistem (`Color(.label)`, `.systemBackground`, etc.)
- **Aksesibiliti** - Label VoiceOver, saiz font dinamik, kontras tinggi

## 📝 Lesen

Projek ini untuk tujuan pembelajaran dan pembangunan peribadi.

---

**Dibina dengan ❤️ untuk pembelajaran SwiftUI**
*Bahasa lalai: Bahasa Melayu*