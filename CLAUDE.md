# CLAUDE.md

Bu dosya, Claude Code'un bu projede çalışırken bilmesi gerekenleri anlatır. Yol haritası, teknik kararlar ve yapılacaklar: **[ROADMAP.md](ROADMAP.md)**.

## Proje

**Overload Pro**: Spor salonunda progressive overload takibi için bir Flutter uygulaması. Kullanıcı bir egzersizi seçer. **Rekorunu ve son seferini** (kg × tekrar, notlar) anında görür, bugün onu geçmeye çalışır, setlerini kaydeder.
- Uygulama egzersiz merkezli. Salon veya makine kavramı yok. Makine varyantları (Machine Shoulder Press gibi) listede ayrı egzersiz olarak yer alır.
- Hazır egzersizler görselli olarak uygulamayla birlikte gelir. Listede olmayan egzersizi kullanıcı isim + fotoğrafla ekler.
- Tamamen çevrimdışı çalışır: hesap, sunucu, analitik ve reklam yok. Veri yalnızca cihazda tutulur.
- Diller: Türkçe ve İngilizce. Hedef: Şubat 2027'de Google Play (iOS sonra).
- Geliştirici: Hüseyin Sefa Akçay (tek kişi). Kullanıcıyla Türkçe konuş.

## Komutlar

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # Drift kod üretimi (tablo/sorgu değişince)
flutter gen-l10n                                           # .arb değişince (çıktı: lib/core/generated/l10n)
flutter analyze                                            # her değişiklikten sonra temiz olmalı (very_good_analysis)
flutter test
flutter run
flutter build appbundle --release
tool/build_exercise_images.sh                              # design/exercise_images → assets/exercises/*.webp
tool/update_brand.sh                                       # design/brand → uygulama ikonları + native splash
```

## Mimari

```
lib/
├── core/       # constants, enums, extensions, router, theme, ortak widget'lar, l10n/*.arb → generated/l10n
├── features/   # exercise, history, workout(log), settings, splash … (her biri presentation / bloc / data)
└── product/    # database (Drift), di (get_it locator), init, models, services (görsel, yedekleme)
assets/
├── exercises/  # hazır egzersiz görselleri (<slug>.webp)
└── data/       # exercises_seed.json
```

- **Veritabanı:** Drift (SQLite), `lib/product/database/` (tablolar `tables.dart`, veritabanı `app_database.dart`). Şema ROADMAP'teki "Veri modeli" bölümünde. Şema değişince `dart run drift_dev make-migrations` ile yeni sürüm `drift_schemas/` altına dökülür ve `test/drift/` altında migration testi yazılır.
- **Hazır egzersizler:** `assets/data/exercises_seed.json`. Her açılışta yeni egzersizler eklenir, var olanların adı, kas grubu, ekipmanı ve görseli güncellenir (kullanıcı verisine dokunulmaz). Hazır egzersizin `id`'si `slug`'ıdır.
- **State:** flutter_bloc. Basit ekranlarda Cubit, karmaşık akışlarda Bloc. Liste ve geçmiş ekranları Drift `watch()` akışlarını dinler. Başka bir state management paketi ekleme.
- **DI:** get_it (`product/di/locator.dart`).
- **Katmanlar:** domain (repository arayüzleri, saf modeller) ← data (Drift implementasyonları) ← presentation. UI doğrudan veritabanına erişmez.
- **İş mantığı saf Dart'ta:** rekor hesapları, Epley 1RM, hacim, kg/lb dönüşümü, "bugünün hedefi" ipucu. Hepsi unit testli.
- **Metinler:** UI'daki tüm metinler `AppLocalizations` üzerinden gelir. Yeni metin eklerken hem `app_en.arb` hem `app_tr.arb` güncellenir. Egzersiz isimleri DB'de `nameTr` / `nameEn` alanlarında tutulur.

## Veri ve görsel kuralları (kritik)

- Ağırlık DB'de her zaman **kg** olarak saklanır. lb yalnızca gösterim ayarıdır.
- **Görseller veritabanına yazılmaz.** Hazır egzersizler `assets/exercises/<slug>.webp` kullanır. Kullanıcı görselleri sıkıştırılıp uygulama belgeler klasöründe `exercise_images/<uuid>.webp` olarak saklanır. DB'de **göreli yol** tutulur, mutlak yol tutulmaz.
- Hazır egzersizlerin `slug` değeri sabittir ve değişmez. Seed güncellemesi kullanıcı verisine dokunmadan yalnızca yeni egzersiz ekler veya isim/görsel günceller.
- Kaydı olan bir egzersiz silinmez, arşivlenir (`archivedAt`).
- Şema değişikliği = Drift `schemaVersion` artışı + migration adımı + migration testi. **Veri silen migration yok.**
- Yedek formatı: `.zip` içinde `data.json` (`schemaVersion` alanıyla) ve `images/` klasörü.
- Lisansı doğrulanmamış hiçbir egzersiz görseli projeye eklenmez. Kaynak ve lisans bilgisi uygulamadaki "Hakkında / Lisanslar" sayfasında gösterilir.

## Güvenlik ve sınırlar

- Ağ isteği, analitik, crash raporlama veya reklam SDK'sı eklemeden önce kullanıcıya sor. Gizlilik politikası "hiçbir veri toplanmaz" diyor.
- İmzalama dosyaları (`*.jks`, `*.keystore`, `android/key.properties`) asla commit'lenmez.
- Yeni paket eklemeden önce kullanıcıya sor. ROADMAP'teki "Paketler" tablosunda olanlar onaylı sayılır.
- Paket adı / bundle id Faz 0'da belirlenir ve sonra değiştirilmez.

## Çalışma şekli

1. İşe başlamadan önce ROADMAP.md'deki ilgili fazı oku. Fazların sırasına uy, kapsam dışı maddeleri ekleme.
2. Küçük, odaklı değişiklikler yap. Her görevden sonra `flutter analyze` ve `flutter test` çalıştır.
3. Bir madde bitince ROADMAP.md'de `[ ]` → `[x]` yap.
4. UI değişikliklerini Türkçe ve İngilizce, açık ve koyu temada kontrol et.
5. Ürün önceliği salondaki hızdır: egzersiz 5 saniyede bulunmalı, rekor ve son sefer ilk bakışta görünmeli, bir set en fazla 3 dokunuşta girilebilmeli.
6. Git kuralları aşağıda. Her işte uygulanır.

## Git iş akışı

**Branch'ler**
- `main` her zaman derlenen, testleri geçen, yayınlanabilir durumda kalır. `main`'e doğrudan commit atılmaz, force push yapılmaz.
- Her iş güncel `main`'den açılan kendi branch'inde yapılır: `feature/…`, `fix/…`, `refactor/…`, `chore/…`, `docs/…`, `test/…`. Adlar kısa, küçük harf ve tireli olur (ör. `feature/exercise-history`, `chore/drift-setup`).
- Bir branch = bir konu (bir ROADMAP maddesi veya birbirine bağlı küçük maddeler). Büyük işler birden fazla PR'a bölünür.
- Branch açmadan önce `git fetch` + `git switch main` + `git pull --ff-only`.

**Commit'ler**
- [Conventional Commits](https://www.conventionalcommits.org/) biçimi: `type(scope): özet`. Türler: `feat`, `fix`, `refactor`, `perf`, `test`, `docs`, `chore`, `build`, `ci`, `style`. Scope isteğe bağlı (ör. `db`, `history`, `l10n`).
- Özet İngilizce, emir kipinde, küçük harfle başlar, sonda nokta yok, ~72 karakteri geçmez: `feat(history): show personal record card`.
- Gerekirse gövdede *neden* açıklanır. Kırıcı değişiklikte `BREAKING CHANGE:` satırı eklenir.
- Atomik commit: tek mantıksal değişiklik. Her commit derlenir ve testleri geçer. Biçimlendirme değişiklikleri ayrı commit'te yapılır.
- Commit öncesi: `dart format lib test` → `flutter analyze` → `flutter test`.
- Üretilen dosyalar (Drift `*.g.dart`, `lib/core/generated/l10n`) kaynakla aynı commit'te güncellenir. Clone sonrası proje derlenebilsin diye repoda tutulurlar.

**Claude Code yetkileri**
- Branch açmak ve o branch'te commit atmak serbest (iş ilerledikçe küçük commit'ler).
- `git push`, PR açmak (`gh pr create`), merge, tag ve release yalnızca kullanıcı onayıyla yapılır.
- Asla: `main`'e commit, `--force` push (kendi feature branch'inde `--force-with-lease` kullanıcı onayıyla serbest), `--no-verify`, gizli bilgi içeren dosya commit'lemek, başkasının commit geçmişini yeniden yazmak.

**Pull Request'ler**
- PR başlığı Conventional Commit biçiminde olur, çünkü squash sonrası `main`'deki commit mesajı bu olur.
- Açıklamada şunlar yer alır: ne değişti, neden, nasıl test edildi, UI değiştiyse ekran görüntüsü, ilgili ROADMAP maddesi.
- Merge yöntemi **Squash and merge**. Merge sonrası branch silinir (lokal + uzak).
- CI (GitHub Actions: format kontrolü, analyze, test) yeşil olmadan merge edilmez.

**Sürümler**
- Semantic Versioning: `pubspec.yaml` → `version: MAJOR.MINOR.PATCH+BUILD`. Her mağaza yüklemesinde `BUILD` (Android versionCode) artar.
- Yayına çıkan her sürüm `main` üzerinde `vX.Y.Z` etiketiyle işaretlenir. `CHANGELOG.md` ([Keep a Changelog](https://keepachangelog.com/) biçimi) güncellenir ve GitHub Release oluşturulur.

**Gizli bilgiler**
- `*.jks`, `*.keystore`, `android/key.properties`, `.env*`, servis hesabı JSON'ları `.gitignore`'da durur. Commit öncesi `git status` ve `git diff --staged` ile kontrol edilir.
