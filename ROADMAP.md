# Overload Pro — Yol Haritası

> Hedef: **Şubat 2027 ortasında Google Play'de yayında** olan, her antrenmanda kendi kullandığım bir progressive overload uygulaması.
> Hazırlayan: Hüseyin Sefa Akçay · Son güncelleme: 22 Aralık 2026 (v2: salon kavramı kaldırıldı, egzersiz merkezli akış)

## Ürün fikri

Salonda bir makinenin/hareketin başına geldim ve en son ne yaptığımı hatırlamıyorum. Uygulamayı açıyorum, egzersizi seçiyorum, **rekorumu ve son seferimi** görüyorum, bugün onun üstüne çıkmaya çalışıyorum, setlerimi ve notumu kaydediyorum.

### Temel kullanıcı akışı
1. **Egzersizi bul:** Hazır listeden (görselli) ara veya kas grubuna göre filtrele. Son çalıştıklarım ve favorilerim en üstte.
2. **Geçmişe bak:** Egzersiz sayfasında en üstte:
   - **Rekorum:** en yüksek ağırlık × o ağırlıktaki tekrar (tarihiyle) + en çok tekrar + tahmini 1RM
   - **Son sefer:** tarih, her set (kg × tekrar), notum
   - Altında daha önceki kayıtlar ve ilerleme grafiği
   - Hiç yapılmadıysa boş durum: "Henüz kayıt yok, ilk setini gir"
3. **Bugünü kaydet:** Setler son seferin değerleriyle önceden dolu gelir; +/− ile değiştirip set ekle/sil; not yaz ("son sette 10'a çıktım", "zorlandım"); kaydet. Rekor kırıldıysa kutla.
4. **Listede yoksa ekle:** Özel egzersiz = isim + kas grubu + ekipman + fotoğraf (kamera/galeri).

### Kapsam dışı (v1'de yok)
Salon/makine ayrımı, hesap/giriş, bulut senkronu, sosyal özellikler, yapay zekâ, ücretli abonelik, antrenman programları. Mevcut profil/vücut ağırlığı ekranı v1'de gizlenebilir veya sade tutulur (çekirdek akışın önüne geçmesin).

---

## Teknik kararlar

### Veritabanı: SQLite'ta kal, `sqflite` yerine **Drift**
- Veri ilişkisel (egzersiz → kayıt → setler) ve sorgular "en yüksek ağırlık", "son kayıt", "tarih aralığı" gibi SQL'in güçlü olduğu türden → SQLite doğru seçim.
- **Drift** (SQLite üzerinde, aktif bakımda): tip güvenli sorgular, kod üretimi, `watch()` ile reaktif akışlar (kayıt girilince geçmiş ekranı kendiliğinden güncellenir), sürümlü şema + migration testleri.
- Hive ve Isar yeni proje için önerilmiyor (bakım sorunları).
- Uygulama henüz yayında değil → eski `workouts` tablosunu taşımaya gerek yok; Drift ile **şema v1'den temiz başla**.

### Görseller veritabanına girmez
- **Hazır egzersiz görselleri:** uygulamayla birlikte gelen asset'ler (`assets/exercises/<slug>.webp`). ~120–150 popüler egzersiz, WebP ~600 px, tanesi ~30–60 KB → toplam ~5–8 MB.
- **Kullanıcının eklediği görseller:** `image_picker` → sıkıştır (WebP, maks. ~1080 px) → uygulama belgeler klasöründe `exercise_images/<uuid>.webp` olarak dosya. DB'de **göreli yol** tutulur (iOS'ta uygulama klasörünün mutlak yolu güncellemelerde değişebilir).
- Neden BLOB değil: DB şişer, sorgular ve yedekleme yavaşlar; dosya sistemi bu iş için daha uygun.

### Hazır egzersiz listesinin kaynağı
- **Veri (isim, kas grubu, ekipman, talimat):** `hasaneyldrm/exercises-dataset` JSON verisi **MIT** lisanslı → kullanılabilir (lisans/atıf metnini uygulamanın "Lisanslar" sayfasına koy). Alternatif: free-exercise-db (Unlicense).
- **Görseller — dikkat:** `hasaneyldrm/exercises-dataset` içindeki görseller/GIF'ler **Gym visual'a ait** (© gymvisual.com) ve repoya sahibinin izniyle konmuş; repoyu klonlamak sana kullanım hakkı vermez. Uygulamada kullanmak için **Gym visual'dan ayrı lisans** gerekir. Lisans alınmadan bu görseller projeye eklenmez.
- free-exercise-db görselleri: repoda görsellerin lisansıyla ilgili açık bir soru (issue #12) var; kullanmadan önce oku.
- **v1 kararı (güncel):** Hazır egzersiz görselleri yapay zekâ ile tek tip üretilir (rehber: [docs/EXERCISE_IMAGES.md](docs/EXERCISE_IMAGES.md)). Orijinaller `design/exercise_images/`, uygulamaya giren 600 px WebP kopyaları `assets/exercises/<slug>.webp` (`tool/build_exercise_images.sh`). Önce en sık 20 egzersiz; görseli olmayan egzersizde ikon gösterilir. Kullanılan aracın ticari kullanım şartları yayından önce doğrulanıp "Lisanslar" sayfasına yazılır. Seed formatındaki `imageAsset` alanı bu yolu tutar.
- Yedek plan: Lisansı net olmayan görsel kullanma. Alternatif: kas grubu ikonları/sade illüstrasyonlar, ya da kendi çektiğin fotoğraflar.

### Rakip: Hevy (ve Strong)
- Hevy'de set tipleri (ısınma/normal/drop/failure), egzersiz bazlı grafik ve rekorlar (en ağır, 1RM, en iyi set/seans hacmi) **zaten var**, ama egzersiz istatistikleri Profil → Egzersizler altında, rutin/antrenman merkezli akışın içinde. Ücretsiz sürümde grafik geçmişi son 3 ayla ve özel egzersiz sayısı sınırlı (Pro'da sınırsız).
- **Overload Pro'nun konumu:** "Egzersiz önce" — uygulamayı aç, egzersizi seç, rekor + son sefer ilk ekranda; rutin/sosyal yok; **tüm geçmiş ve sınırsız özel egzersiz ücretsiz**; hesap gerekmez, tamamen çevrimdışı.
- Hedef pazarda Hevy'yi yenmek değil: kendi kullandığım, sade, yayında olan bir uygulama.
- Türkçe isimler elle eklenecek (`nameTr`), makine varyantları (Machine Shoulder Press, Lat Pulldown, Leg Press, Chest Press, Pec Deck…) listede ayrı egzersiz olarak bulunmalı.
- Seed verisi: `assets/data/exercises_seed.json` → ilk açılışta DB'ye yüklenir; uygulama güncellemesinde yeni hazır egzersizler eklenir, kullanıcının verisine dokunulmaz.

### Paketler
| Durum | Paket | Not |
|---|---|---|
| Kalıyor | flutter_bloc (+ Cubit), get_it, fl_chart, intl, flutter_localizations, shared_preferences (ayarlar), image_picker, uuid, very_good_analysis | |
| Eklendi | `material_ui`, `cupertino_ui` | Flutter 3.47+ ile `package:flutter/material.dart` yerine |
| Eklendi (dev) | `flutter_native_splash` | Native açılış ekranı (`flutter_native_splash.yaml`); Flutter tarafında splash ekranı yok |
| Eklendi (dev) | `flutter_launcher_icons` | Uygulama ikonları (`flutter_launcher_icons.yaml`); kaynaklar `design/brand/` → `swift tool/brand_assets.swift` |
| Değişiyor | `sqflite` → `drift`, `drift_flutter`, `drift_dev`, `build_runner` | |
| Eklenecek | `flutter_image_compress` (görsel sıkıştırma), `share_plus` + `file_picker` (yedek dışa/içe aktarma), `archive` (JSON + görselleri tek .zip) | Eklemeden önce son sürüm/uyumluluk kontrolü |
| Opsiyonel | `go_router` (adlandırılmış route'lar yerine) | Sadece navigasyon karmaşıklaşırsa |

### Veri modeli (Drift şema v1)
- `exercises`: id, slug (hazırlar için sabit), nameTr, nameEn, primaryMuscle, equipment (machine, barbell, dumbbell, cable, smith, bodyweight, other), imageAsset?, imagePath?, isCustom, isFavorite, archivedAt?, createdAt
- `exercise_logs` (bir egzersizin bir günkü kaydı): id, exerciseId, performedAt, note?, createdAt
- `sets`: id, logId, orderIndex, weightKg, reps, setType (normal, warmUp, dropSet, failure), rir?
- İndeksler: `exercise_logs(exerciseId, performedAt)`, `sets(logId)`
- Türetilen (saklanmaz, sorgu/saf Dart ile): rekor ağırlık, rekor tekrar, tahmini 1RM (Epley), son kayıt, toplam hacim
- `user_profile` (tek satır): name?, heightCm?, targetWeightKg?, birthDate?, photoPath? (göreli)
- `body_weights`: id, weightKg, measuredAt, note?
- Ayarlar (`shared_preferences`): birim kg/lb, tema, dil

---

## Faz 0 — Hijyen (22–24 Aralık)

**Git altyapısı (ilk iş)**
- [ ] Eski uzak branch'i temizle (`feature/profile-history-enhancements` zaten merge edilmiş)
- [x] `docs/project-setup` branch'i: ROADMAP.md, CLAUDE.md, `docs/`, `design/` → ilk PR
- [x] `.gitignore`'a gizli bilgi bloğu ekle (`*.jks`, `*.keystore`, `**/android/key.properties`, `.env*`, servis hesabı JSON'ları, `/coverage/`)
- [x] GitHub Actions CI (`.github/workflows/ci.yml`): `push` (main) ve `pull_request`'te `flutter pub get` → `dart format --set-exit-if-changed lib test` → `flutter analyze` → `flutter test`
- [x] PR şablonu (`.github/pull_request_template.md`): ne / neden / nasıl test edildi / ekran görüntüsü / ROADMAP maddesi
- [x] GitHub ayarları: yalnızca **Squash merge** açık, "Automatically delete head branches" açık, `main` için branch koruması (PR zorunlu, CI yeşil olmalı, force push kapalı)
- [x] `CHANGELOG.md` (Keep a Changelog, `## [Unreleased]`)

**Kod**
- [x] Güncel Flutter ile `flutter pub get`, `flutter analyze`, Android + iOS derlemesi (Flutter 3.50.4)
- [x] Paket adı: `com.example.overload_pro_app` → kalıcı ad `com.hsefakcay.overloadpro`, Android `applicationId`/`namespace` + iOS bundle id. **Yayından sonra değiştirilemez.**
- [x] Uygulama adı her yerde **Overload Pro** (`AppConstants.appName` şu an "Weight Tracker")
- [x] Çift tanımlı `SetType` enum'unu tek yere topla
- [x] README'yi güncelle

## Faz 1 — Drift ve yeni veri katmanı (25 Aralık – 1 Ocak)

- [x] `sqflite` / `DatabaseHelper` kaldır, Drift kur; yukarıdaki şema v1 (setlerde `note` ve `completedAt` de var; eski veri ilk açılışta tek seferlik taşınır, eski dosya `*.imported` olarak saklanır)
- [x] Repository arayüzleri (domain) + Drift implementasyonları (data); UI doğrudan DB'ye erişmesin
- [x] Sorgular: egzersiz arama/filtre, son kayıt, egzersizin tüm kayıtları (setleriyle), rekorlar, son çalışılan egzersizler (`watchSets()` akışı + saf Dart gruplama/rekor fonksiyonları)
- [x] Saf Dart: `RecordCalculator` (rekor ağırlık/tekrar, Epley 1RM, hacim) + unit testler
- [x] Migration test altyapısı (`drift_dev schema dump` + şema testleri) — v1'den itibaren her şema değişikliği testli
- [x] Repository testleri (in-memory Drift)
- [ ] Profil ve vücut ağırlığı kayıtları `shared_preferences`'tan Drift'e taşınsın (yedeğe girsin, büyüyen veri JSON metninde durmasın); mevcut veri ilk açılışta tek seferlik aktarılır. `shared_preferences` yalnızca ayarlar için kalır
- [ ] Profil fotoğrafı `tmp` içindeki mutlak yol yerine belgeler klasörüne kopyalanıp göreli yolla saklansın

## Faz 2 — Egzersiz kütüphanesi ve görseller (2–6 Ocak)

- [ ] ~120–150 egzersiz seç (makine varyantları dahil), Türkçe/İngilizce isim, kas grubu, ekipman — MIT lisanslı JSON veriden
- [ ] Kas grubu / ekipman ikon seti (lisanssız sorun yaratmayan: kendi çizimin veya açık lisanslı ikon paketi)
- [ ] `exercises_seed.json` hazırla (`imageAsset` alanı boş bırakılabilir)
- [ ] (Lisans alınırsa) görselleri WebP'ye çevir, `assets/exercises/` altına koy, atıf metnini ekle
- [ ] İlk açılışta seed yükleme + güncellemede yeni hazır egzersizleri ekleme (kullanıcı verisine dokunmadan)
- [ ] Özel egzersiz ekleme: isim, kas grubu, ekipman, fotoğraf (kamera/galeri → sıkıştır → dosya)
- [ ] Özel egzersiz düzenle / arşivle (kayıtları olan egzersiz silinmez, arşivlenir)

## Faz 3 — Çekirdek akış (7–14 Ocak)

- [ ] **Egzersiz listesi:** arama, kas grubu filtreleri, "Son çalıştıkların", favoriler; görsel küçük resimleri
- [ ] **Egzersiz sayfası:** Rekorum kartı → Son sefer kartı → önceki kayıtlar → ilerleme grafiği; boş durum
- [ ] **Bugünü kaydet ekranı:** son seferin setleriyle önceden dolu; ağırlık (±2,5 kg) ve tekrar (±1) için +/−; set ekle/sil/kopyala; set tipi; not alanı; tek dokunuşla kaydet
- [ ] Rekor kırıldıysa kutlama (kısa animasyon + rozet)
- [ ] (Opsiyonel) "Bugünün hedefi" ipucu: son sefere göre "+2,5 kg veya +1 tekrar dene"
- [x] Kayıt düzenle/sil
- [ ] **Geçmiş ekranı:** gün gün hangi egzersizler yapıldı
- [ ] Ayarlar: kg/lb, tema, dil

## Faz 4 — Yedekleme ve cila (15–18 Ocak)

- [ ] **Dışa aktar:** tüm veri JSON (`schemaVersion` alanıyla) + özel görseller → tek `.zip`, paylaş menüsüyle (Drive, e-posta, dosyalar)
- [ ] **İçe aktar:** `.zip` seç → sürüm kontrolü → geri yükle
- [ ] Boş durumlar, hata mesajları, yükleme durumları
- [ ] Widget testleri: egzersiz seç → geçmişi gör → set kaydet akışı
- [ ] Kendi antrenmanlarında gerçek kullanım; takıldığın yerleri düzelt

## Faz 5 — Mağaza hazırlığı ve kapalı test (18–20 Ocak, test ~20 Ocak → ~3 Şubat)

- [ ] Uygulama ikonu, splash, TR + EN mağaza görselleri (en az 4 ekran görüntüsü), kısa/uzun açıklama
- [ ] Gizlilik politikası (GitHub Pages): "Veriler yalnızca cihazda saklanır, hiçbir veri toplanmaz/paylaşılmaz"
- [ ] Play Console: Data safety (veri toplanmıyor), içerik derecelendirme, hedef kitle; hazır görsellerin kaynağı/lisansı için uygulama içinde "Hakkında / Lisanslar" sayfası
- [ ] İmzalama: upload keystore, `key.properties` **.gitignore'da**, keystore'u güvenli yere yedekle
- [ ] `flutter build appbundle --release`, sürüm `1.0.0+1`
- [ ] Google Play geliştirici hesabı (tek seferlik 25 USD)
- [ ] **Kapalı test:** 15–20 kişi topla (salon arkadaşları, sınıf, aile); en az 12 kişi **14 gün kesintisiz** testte kalmalı ve uygulamayı gerçekten kullanmalı. Gelen hataları düzelt
- [ ] 14 gün sonunda üretim erişimi başvurusu

## Faz 6 — Yayın (Şubat ortası)

- [ ] Üretim yayını; CV ve LinkedIn'e Play Store linki
- [ ] İlk kullanıcılardan geri bildirim → 1.1 planı

## Sonrası (fikir havuzu)

- iOS sürümü (Apple Developer Program, yıllık ücret) — aynı Flutter kodu
- Ana ekran widget'ı (son çalışılan egzersiz + rekor)
- Dinlenme zamanlayıcısı, plaka hesaplayıcı
- Antrenman şablonları (Push-Pull-Legs vb.)
- Health Connect / Apple Health
- İsteğe bağlı bulut yedek

---

## Başarı ölçütleri (yayına hazır mı?)

- [ ] Egzersizi bulup rekor + son seferi görmek 5 saniyeden kısa sürüyor
- [ ] Bir set en fazla 3 dokunuşta giriliyor
- [ ] 2 hafta boyunca kendi antrenmanımda yalnızca bu uygulamayı kullandım
- [ ] Dışa aktar → uygulamayı sil → içe aktar: tüm veri ve özel görseller geri geliyor
- [ ] `flutter analyze` temiz, testler geçiyor, imzalı release AAB hazır
