# Egzersiz Görselleri — Üretim Rehberi (ilk 20)

Hazır egzersiz görsellerini yapay zekâ ile **tek tip** üretmek için kullanılır. Her egzersizde yalnızca şablondaki değişkenler değişir.

## Kurallar
- Görselde yazı, etiket, ok, logo yok (egzersiz adı uygulamada gösterilir; Türkçe/İngilizce).
- Hep aynı karakter, kıyafet, beyaz arka plan, kare (1:1), iki panel (sol başlangıç, sağ bitiş).
- Yalnızca doğru kaslar vurgulanır (birincil koyu, ikincil açık).
- Dosya adı = `slug` (ör. `bench_press.png`). Uygulamaya eklenirken ~600 px WebP'ye çevrilir → `assets/exercises/<slug>.webp`.
- Kullanılan aracın ticari kullanım şartlarını kontrol et; aracı ve tarihi aşağıdaki tabloya not et.

## Kontrol listesi (her görsel için)
Ölçüt: **Kullanıcı görsele bakınca doğru egzersizi tanıyabiliyor mu?** Form detayında mükemmellik aranmaz.
- [ ] Egzersiz ve ekipman ilk bakışta tanınıyor
- [ ] Belirgin bir anatomi hatası yok (fazladan el/parmak, kopuk uzuv, bozuk yüz)
- [ ] Görselde yazı/harf/sayı yok
- [ ] Diğer görsellerle aynı karakter ve tarz
- Orijinal dosyayı `design/exercise_images/<slug>.jpg` olarak sakla (uygulamaya WebP'si girer)

## Uygulamaya ekleme
1. Üretilen görseli `design/exercise_images/` klasörüne koy. Ad önemli değil (`Bench Press.jpeg` da olur); script küçük harf + `_` yapar. Ad listedeki `slug` ile birebir aynı değilse elle düzelt.
2. `tool/build_exercise_images.sh` çalıştır → `assets/exercises/<slug>.webp` (600 px, WebP, ~20–30 KB) üretilir.
3. Egzersizin `imageUrl` alanı `assets/exercises/<slug>.webp` olur. Görseli olmayan egzersizde uygulama ikon gösterir.
4. Bu tablodaki durumu ✅ yap.

## Şablon
```text
Fitness app exercise illustration of {en} ({equip}). Square 1:1 image, pure white background, two side-by-side panels separated by a thin light-grey vertical line: left panel = start position, right panel = end position. The same athletic adult male in both panels: short dark hair, shirtless, plain navy-blue athletic shorts, white sneakers. Clean semi-realistic digital illustration, soft shading, even studio lighting, {view} so the full range of motion is clear. Highlight ONLY these muscles in red-orange: {primary}. Lighter orange tint on: {secondary}. All other muscles in natural skin tone. Equipment in neutral grey and black, and it must be the exact same equipment with identical shape and position in both panels. Correct form: {cues}. No text, no letters, no labels, no arrows, no numbers, no logos, no watermark, no other people, no background objects.
```

## Liste
| # | slug | Türkçe | English | Grup | Birincil kas | İkincil kas | Durum |
|---|---|---|---|---|---|---|---|
| 1 | `bench_press` | Bench Press | Barbell Bench Press | Göğüs | chest (pectoralis major) | front deltoids, triceps | ✅ |
| 2 | `incline_dumbbell_press` | Eğimli Dumbbell Press | Incline Dumbbell Press | Göğüs | upper chest (clavicular pectoralis) | front deltoids, triceps | ✅ |
| 3 | `machine_chest_press` | Makinede Göğüs Press | Machine Chest Press | Göğüs | chest (pectoralis major) | front deltoids, triceps | ✅ |
| 4 | `pec_deck` | Pec Deck (Makinede Fly) | Pec Deck Machine Fly | Göğüs | chest (pectoralis major) | front deltoids | ✅ |
| 5 | `lat_pulldown` | Lat Pulldown | Lat Pulldown | Sırt | latissimus dorsi | biceps, rear deltoids, lower trapezius | ✅ |
| 6 | `seated_cable_row` | Oturarak Kablo Row | Seated Cable Row | Sırt | latissimus dorsi, rhomboids, middle trapezius | biceps, rear deltoids | ☐ |
| 7 | `barbell_row` | Barbell Row | Bent-Over Barbell Row | Sırt | latissimus dorsi, rhomboids, middle trapezius | rear deltoids, biceps, lower back | ✅ |
| 8 | `pull_up` | Barfiks | Pull-Up | Sırt | latissimus dorsi | biceps, rear deltoids, lower trapezius | ☐ |
| 9 | `back_squat` | Squat | Barbell Back Squat | Bacak | quadriceps, gluteus maximus | hamstrings, adductors, lower back | ☐ |
| 10 | `leg_press` | Leg Press | Leg Press | Bacak | quadriceps, gluteus maximus | hamstrings, adductors | ☐ |
| 11 | `romanian_deadlift` | Romanian Deadlift | Romanian Deadlift | Bacak | hamstrings, gluteus maximus | lower back (erector spinae) | ☐ |
| 12 | `deadlift` | Deadlift | Conventional Deadlift | Bacak / Sırt | gluteus maximus, hamstrings, lower back (erector spinae) | quadriceps, trapezius, forearms | ☐ |
| 13 | `leg_extension` | Leg Extension | Leg Extension | Bacak | quadriceps | none | ☐ |
| 14 | `lying_leg_curl` | Yatarak Leg Curl | Lying Leg Curl | Bacak | hamstrings | calves | ☐ |
| 15 | `machine_shoulder_press` | Makinede Omuz Press | Machine Shoulder Press | Omuz | front deltoids, lateral deltoids | triceps, upper trapezius | ✅ |
| 16 | `dumbbell_lateral_raise` | Dumbbell Yana Açış | Dumbbell Lateral Raise | Omuz | lateral deltoids | upper trapezius, front deltoids | ✅ |
| 17 | `barbell_curl` | Barbell Curl | Barbell Curl | Kol | biceps | forearms (brachioradialis) | ✅ |
| 18 | `cable_triceps_pushdown` | Kablo Triceps Pushdown | Cable Triceps Pushdown | Kol | triceps | forearms | ☐ |
| 19 | `hip_thrust` | Hip Thrust | Barbell Hip Thrust | Kalça | gluteus maximus | hamstrings, quadriceps | ☐ |
| 20 | `standing_calf_raise` | Ayakta Kalf Raise | Standing Calf Raise | Bacak | calves (gastrocnemius, soleus) | none | ☐ |
| 21 | `cable_crossover` | Kablo Crossover | Cable Crossover | Göğüs | chest (pectoralis major) | front deltoids | ✅ |

## Hazır istemler (kopyala-yapıştır)

### 1. Bench Press — `bench_press`
```text
Fitness app exercise illustration of Barbell Bench Press (barbell on a flat bench with a rack). Square 1:1 image, pure white background, two side-by-side panels separated by a thin light-grey vertical line: left panel = start position, right panel = end position. The same athletic adult male in both panels: short dark hair, shirtless, plain navy-blue athletic shorts, white sneakers. Clean semi-realistic digital illustration, soft shading, even studio lighting, side view so the full range of motion is clear. Highlight ONLY these muscles in red-orange: chest (pectoralis major). Lighter orange tint on: front deltoids, triceps. All other muscles in natural skin tone. Equipment in neutral grey and black, and it must be the exact same equipment with identical shape and position in both panels. Correct form: lying flat on the bench, feet flat on the floor, start with arms extended holding the bar over the chest, end with the bar touching the lower chest, elbows about 45 degrees from the torso. No text, no letters, no labels, no arrows, no numbers, no logos, no watermark, no other people, no background objects.
```

### 2. Eğimli Dumbbell Press — `incline_dumbbell_press`
```text
Fitness app exercise illustration of Incline Dumbbell Press (two dumbbells on a bench inclined about 30 degrees). Square 1:1 image, pure white background, two side-by-side panels separated by a thin light-grey vertical line: left panel = start position, right panel = end position. The same athletic adult male in both panels: short dark hair, shirtless, plain navy-blue athletic shorts, white sneakers. Clean semi-realistic digital illustration, soft shading, even studio lighting, three-quarter front view so the full range of motion is clear. Highlight ONLY these muscles in red-orange: upper chest (clavicular pectoralis). Lighter orange tint on: front deltoids, triceps. All other muscles in natural skin tone. Equipment in neutral grey and black, and it must be the exact same equipment with identical shape and position in both panels. Correct form: back on the inclined bench, start with dumbbells at upper-chest level, end with arms extended above the upper chest, dumbbells close together, wrists straight. No text, no letters, no labels, no arrows, no numbers, no logos, no watermark, no other people, no background objects.
```

### 3. Makinede Göğüs Press — `machine_chest_press`
```text
Fitness app exercise illustration of Machine Chest Press (seated plate-loaded or selectorized chest press machine with horizontal handles). Square 1:1 image, pure white background, two side-by-side panels separated by a thin light-grey vertical line: left panel = start position, right panel = end position. The same athletic adult male in both panels: short dark hair, shirtless, plain navy-blue athletic shorts, white sneakers. Clean semi-realistic digital illustration, soft shading, even studio lighting, side view so the full range of motion is clear. Highlight ONLY these muscles in red-orange: chest (pectoralis major). Lighter orange tint on: front deltoids, triceps. All other muscles in natural skin tone. Equipment in neutral grey and black, and it must be the exact same equipment with identical shape and position in both panels. Correct form: seated upright with back against the pad, start with handles at chest level and elbows bent, end with arms extended forward horizontally. No text, no letters, no labels, no arrows, no numbers, no logos, no watermark, no other people, no background objects.
```

### 4. Pec Deck (Makinede Fly) — `pec_deck`
```text
Fitness app exercise illustration of Pec Deck Machine Fly (seated pec deck fly machine with two arm handles). Square 1:1 image, pure white background, two side-by-side panels separated by a thin light-grey vertical line: left panel = start position, right panel = end position. The same athletic adult male in both panels: short dark hair, shirtless, plain navy-blue athletic shorts, white sneakers. Clean semi-realistic digital illustration, soft shading, even studio lighting, front view so the full range of motion is clear. Highlight ONLY these muscles in red-orange: chest (pectoralis major). Lighter orange tint on: front deltoids. All other muscles in natural skin tone. Equipment in neutral grey and black, and it must be the exact same equipment with identical shape and position in both panels. Correct form: seated upright, slight bend in the elbows kept constant, start with arms open wide to the sides, end with handles brought together in front of the chest. No text, no letters, no labels, no arrows, no numbers, no logos, no watermark, no other people, no background objects.
```

### 5. Lat Pulldown — `lat_pulldown`
```text
Fitness app exercise illustration of Lat Pulldown (cable lat pulldown machine with a long straight bar and thigh pads). Square 1:1 image, pure white background, two side-by-side panels separated by a thin light-grey vertical line: left panel = start position, right panel = end position. The same athletic adult male in both panels: short dark hair, shirtless, plain navy-blue athletic shorts, white sneakers. Clean semi-realistic digital illustration, soft shading, even studio lighting, three-quarter back view so the full range of motion is clear. Highlight ONLY these muscles in red-orange: latissimus dorsi. Lighter orange tint on: biceps, rear deltoids, lower trapezius. All other muscles in natural skin tone. Equipment in neutral grey and black, and it must be the exact same equipment with identical shape and position in both panels. Correct form: seated with thighs under the pads, wide overhand grip, start with arms fully extended overhead, end with the bar pulled to the upper chest, chest up, slight lean back. No text, no letters, no labels, no arrows, no numbers, no logos, no watermark, no other people, no background objects.
```

### 6. Oturarak Kablo Row — `seated_cable_row`
```text
Fitness app exercise illustration of Seated Cable Row (low cable row station with a V-handle and foot platform). Square 1:1 image, pure white background, two side-by-side panels separated by a thin light-grey vertical line: left panel = start position, right panel = end position. The same athletic adult male in both panels: short dark hair, shirtless, plain navy-blue athletic shorts, white sneakers. Clean semi-realistic digital illustration, soft shading, even studio lighting, side view so the full range of motion is clear. Highlight ONLY these muscles in red-orange: latissimus dorsi, rhomboids, middle trapezius. Lighter orange tint on: biceps, rear deltoids. All other muscles in natural skin tone. Equipment in neutral grey and black, and it must be the exact same equipment with identical shape and position in both panels. Correct form: seated with knees slightly bent and feet on the platform, back straight and upright, start with arms extended forward, end with the handle pulled to the lower abdomen and shoulder blades squeezed. No text, no letters, no labels, no arrows, no numbers, no logos, no watermark, no other people, no background objects.
```

### 7. Barbell Row — `barbell_row`
```text
Fitness app exercise illustration of Bent-Over Barbell Row (barbell with plates). Square 1:1 image, pure white background, two side-by-side panels separated by a thin light-grey vertical line: left panel = start position, right panel = end position. The same athletic adult male in both panels: short dark hair, shirtless, plain navy-blue athletic shorts, white sneakers. Clean semi-realistic digital illustration, soft shading, even studio lighting, side view so the full range of motion is clear. Highlight ONLY these muscles in red-orange: latissimus dorsi, rhomboids, middle trapezius. Lighter orange tint on: rear deltoids, biceps, lower back. All other muscles in natural skin tone. Equipment in neutral grey and black, and it must be the exact same equipment with identical shape and position in both panels. Correct form: hinged at the hips with the torso about 45 degrees, flat back, knees slightly bent, start with the bar hanging at arm's length below the knees, end with the bar pulled to the lower ribs. No text, no letters, no labels, no arrows, no numbers, no logos, no watermark, no other people, no background objects.
```

### 8. Barfiks — `pull_up`
```text
Fitness app exercise illustration of Pull-Up (overhead pull-up bar). Square 1:1 image, pure white background, two side-by-side panels separated by a thin light-grey vertical line: left panel = start position, right panel = end position. The same athletic adult male in both panels: short dark hair, shirtless, plain navy-blue athletic shorts, white sneakers. Clean semi-realistic digital illustration, soft shading, even studio lighting, three-quarter back view so the full range of motion is clear. Highlight ONLY these muscles in red-orange: latissimus dorsi. Lighter orange tint on: biceps, rear deltoids, lower trapezius. All other muscles in natural skin tone. Equipment in neutral grey and black, and it must be the exact same equipment with identical shape and position in both panels. Correct form: overhand grip slightly wider than shoulders, start hanging with arms fully extended, end with the chin above the bar, legs straight or slightly bent, no swinging. No text, no letters, no labels, no arrows, no numbers, no logos, no watermark, no other people, no background objects.
```

### 9. Squat — `back_squat`
```text
Fitness app exercise illustration of Barbell Back Squat (barbell with plates resting on the upper back). Square 1:1 image, pure white background, two side-by-side panels separated by a thin light-grey vertical line: left panel = start position, right panel = end position. The same athletic adult male in both panels: short dark hair, shirtless, plain navy-blue athletic shorts, white sneakers. Clean semi-realistic digital illustration, soft shading, even studio lighting, side view so the full range of motion is clear. Highlight ONLY these muscles in red-orange: quadriceps, gluteus maximus. Lighter orange tint on: hamstrings, adductors, lower back. All other muscles in natural skin tone. Equipment in neutral grey and black, and it must be the exact same equipment with identical shape and position in both panels. Correct form: bar on the upper back, feet shoulder-width apart, start standing tall, end with thighs parallel to the floor, chest up, knees tracking over the toes, heels on the floor. No text, no letters, no labels, no arrows, no numbers, no logos, no watermark, no other people, no background objects.
```

### 10. Leg Press — `leg_press`
```text
Fitness app exercise illustration of Leg Press (45-degree sled leg press machine with a large footplate). Square 1:1 image, pure white background, two side-by-side panels separated by a thin light-grey vertical line: left panel = start position, right panel = end position. The same athletic adult male in both panels: short dark hair, shirtless, plain navy-blue athletic shorts, white sneakers. Clean semi-realistic digital illustration, soft shading, even studio lighting, side view so the full range of motion is clear. Highlight ONLY these muscles in red-orange: quadriceps, gluteus maximus. Lighter orange tint on: hamstrings, adductors. All other muscles in natural skin tone. Equipment in neutral grey and black, and it must be the exact same equipment with identical shape and position in both panels. Correct form: back flat against the seat, feet shoulder-width on the footplate, start with legs almost straight (knees not locked), end with knees bent about 90 degrees. No text, no letters, no labels, no arrows, no numbers, no logos, no watermark, no other people, no background objects.
```

### 11. Romanian Deadlift — `romanian_deadlift`
```text
Fitness app exercise illustration of Romanian Deadlift (barbell with plates). Square 1:1 image, pure white background, two side-by-side panels separated by a thin light-grey vertical line: left panel = start position, right panel = end position. The same athletic adult male in both panels: short dark hair, shirtless, plain navy-blue athletic shorts, white sneakers. Clean semi-realistic digital illustration, soft shading, even studio lighting, side view so the full range of motion is clear. Highlight ONLY these muscles in red-orange: hamstrings, gluteus maximus. Lighter orange tint on: lower back (erector spinae). All other muscles in natural skin tone. Equipment in neutral grey and black, and it must be the exact same equipment with identical shape and position in both panels. Correct form: start standing tall holding the bar at the thighs, end hinged at the hips with the bar at mid-shin, flat back, knees only slightly bent, bar close to the legs. No text, no letters, no labels, no arrows, no numbers, no logos, no watermark, no other people, no background objects.
```

### 12. Deadlift — `deadlift`
```text
Fitness app exercise illustration of Conventional Deadlift (barbell with plates on the floor). Square 1:1 image, pure white background, two side-by-side panels separated by a thin light-grey vertical line: left panel = start position, right panel = end position. The same athletic adult male in both panels: short dark hair, shirtless, plain navy-blue athletic shorts, white sneakers. Clean semi-realistic digital illustration, soft shading, even studio lighting, side view so the full range of motion is clear. Highlight ONLY these muscles in red-orange: gluteus maximus, hamstrings, lower back (erector spinae). Lighter orange tint on: quadriceps, trapezius, forearms. All other muscles in natural skin tone. Equipment in neutral grey and black, and it must be the exact same equipment with identical shape and position in both panels. Correct form: start with the bar on the floor, hips hinged, flat back, arms straight just outside the knees, end standing fully upright with the bar at the hips, shoulders back. No text, no letters, no labels, no arrows, no numbers, no logos, no watermark, no other people, no background objects.
```

### 13. Leg Extension — `leg_extension`
```text
Fitness app exercise illustration of Leg Extension (seated leg extension machine with a shin pad). Square 1:1 image, pure white background, two side-by-side panels separated by a thin light-grey vertical line: left panel = start position, right panel = end position. The same athletic adult male in both panels: short dark hair, shirtless, plain navy-blue athletic shorts, white sneakers. Clean semi-realistic digital illustration, soft shading, even studio lighting, side view so the full range of motion is clear. Highlight ONLY these muscles in red-orange: quadriceps. Lighter orange tint on: nothing (no secondary highlight). All other muscles in natural skin tone. Equipment in neutral grey and black, and it must be the exact same equipment with identical shape and position in both panels. Correct form: seated with back against the pad, shin pad on the lower shins, start with knees bent about 90 degrees, end with legs fully extended forward. No text, no letters, no labels, no arrows, no numbers, no logos, no watermark, no other people, no background objects.
```

### 14. Yatarak Leg Curl — `lying_leg_curl`
```text
Fitness app exercise illustration of Lying Leg Curl (prone lying leg curl machine with an ankle pad). Square 1:1 image, pure white background, two side-by-side panels separated by a thin light-grey vertical line: left panel = start position, right panel = end position. The same athletic adult male in both panels: short dark hair, shirtless, plain navy-blue athletic shorts, white sneakers. Clean semi-realistic digital illustration, soft shading, even studio lighting, side view so the full range of motion is clear. Highlight ONLY these muscles in red-orange: hamstrings. Lighter orange tint on: calves. All other muscles in natural skin tone. Equipment in neutral grey and black, and it must be the exact same equipment with identical shape and position in both panels. Correct form: lying face down on the machine, ankle pad behind the lower calves, start with legs straight, end with knees bent and heels pulled toward the glutes, hips pressed to the pad. No text, no letters, no labels, no arrows, no numbers, no logos, no watermark, no other people, no background objects.
```

### 15. Makinede Omuz Press — `machine_shoulder_press`
```text
Fitness app exercise illustration of Machine Shoulder Press (seated shoulder press machine with two vertical handles). Square 1:1 image, pure white background, two side-by-side panels separated by a thin light-grey vertical line: left panel = start position, right panel = end position. The same athletic adult male in both panels: short dark hair, shirtless, plain navy-blue athletic shorts, white sneakers. Clean semi-realistic digital illustration, soft shading, even studio lighting, three-quarter front view so the full range of motion is clear. Highlight ONLY these muscles in red-orange: front deltoids, lateral deltoids. Lighter orange tint on: triceps, upper trapezius. All other muscles in natural skin tone. Equipment in neutral grey and black, and it must be the exact same equipment with identical shape and position in both panels. Correct form: seated upright with back against the pad, start with handles at shoulder level and elbows bent, end with arms extended overhead (not locked), the machine arms keep the same shape in both panels. No text, no letters, no labels, no arrows, no numbers, no logos, no watermark, no other people, no background objects.
```

### 16. Dumbbell Yana Açış — `dumbbell_lateral_raise`
```text
Fitness app exercise illustration of Dumbbell Lateral Raise (two light dumbbells). Square 1:1 image, pure white background, two side-by-side panels separated by a thin light-grey vertical line: left panel = start position, right panel = end position. The same athletic adult male in both panels: short dark hair, shirtless, plain navy-blue athletic shorts, white sneakers. Clean semi-realistic digital illustration, soft shading, even studio lighting, front view so the full range of motion is clear. Highlight ONLY these muscles in red-orange: lateral deltoids. Lighter orange tint on: upper trapezius, front deltoids. All other muscles in natural skin tone. Equipment in neutral grey and black, and it must be the exact same equipment with identical shape and position in both panels. Correct form: standing tall, slight bend in the elbows, start with dumbbells at the sides of the thighs, end with arms raised out to the sides to shoulder height, palms facing down. No text, no letters, no labels, no arrows, no numbers, no logos, no watermark, no other people, no background objects.
```

### 17. Barbell Curl — `barbell_curl`
```text
Fitness app exercise illustration of Barbell Curl (straight barbell). Square 1:1 image, pure white background, two side-by-side panels separated by a thin light-grey vertical line: left panel = start position, right panel = end position. The same athletic adult male in both panels: short dark hair, shirtless, plain navy-blue athletic shorts, white sneakers. Clean semi-realistic digital illustration, soft shading, even studio lighting, side view so the full range of motion is clear. Highlight ONLY these muscles in red-orange: biceps. Lighter orange tint on: forearms (brachioradialis). All other muscles in natural skin tone. Equipment in neutral grey and black, and it must be the exact same equipment with identical shape and position in both panels. Correct form: standing tall, underhand grip shoulder-width, elbows fixed at the sides, start with arms extended and the bar at the thighs, end with the bar curled to shoulder level. No text, no letters, no labels, no arrows, no numbers, no logos, no watermark, no other people, no background objects.
```

### 18. Kablo Triceps Pushdown — `cable_triceps_pushdown`
```text
Fitness app exercise illustration of Cable Triceps Pushdown (high cable pulley with a straight bar attachment). Square 1:1 image, pure white background, two side-by-side panels separated by a thin light-grey vertical line: left panel = start position, right panel = end position. The same athletic adult male in both panels: short dark hair, shirtless, plain navy-blue athletic shorts, white sneakers. Clean semi-realistic digital illustration, soft shading, even studio lighting, side view so the full range of motion is clear. Highlight ONLY these muscles in red-orange: triceps. Lighter orange tint on: forearms. All other muscles in natural skin tone. Equipment in neutral grey and black, and it must be the exact same equipment with identical shape and position in both panels. Correct form: standing upright facing the cable, elbows tucked at the sides, start with forearms raised and elbows bent about 90 degrees, end with arms fully extended down. No text, no letters, no labels, no arrows, no numbers, no logos, no watermark, no other people, no background objects.
```

### 19. Hip Thrust — `hip_thrust`
```text
Fitness app exercise illustration of Barbell Hip Thrust (barbell with plates and a flat bench). Square 1:1 image, pure white background, two side-by-side panels separated by a thin light-grey vertical line: left panel = start position, right panel = end position. The same athletic adult male in both panels: short dark hair, shirtless, plain navy-blue athletic shorts, white sneakers. Clean semi-realistic digital illustration, soft shading, even studio lighting, side view so the full range of motion is clear. Highlight ONLY these muscles in red-orange: gluteus maximus. Lighter orange tint on: hamstrings, quadriceps. All other muscles in natural skin tone. Equipment in neutral grey and black, and it must be the exact same equipment with identical shape and position in both panels. Correct form: upper back resting on the edge of the bench, bar across the hips, feet flat on the floor, start with hips lowered toward the floor, end with hips lifted so the torso and thighs form a straight line, knees at 90 degrees. No text, no letters, no labels, no arrows, no numbers, no logos, no watermark, no other people, no background objects.
```

### 20. Ayakta Kalf Raise — `standing_calf_raise`
```text
Fitness app exercise illustration of Standing Calf Raise (standing calf raise machine with shoulder pads and a step block). Square 1:1 image, pure white background, two side-by-side panels separated by a thin light-grey vertical line: left panel = start position, right panel = end position. The same athletic adult male in both panels: short dark hair, shirtless, plain navy-blue athletic shorts, white sneakers. Clean semi-realistic digital illustration, soft shading, even studio lighting, side view so the full range of motion is clear. Highlight ONLY these muscles in red-orange: calves (gastrocnemius, soleus). Lighter orange tint on: nothing (no secondary highlight). All other muscles in natural skin tone. Equipment in neutral grey and black, and it must be the exact same equipment with identical shape and position in both panels. Correct form: shoulders under the pads, balls of the feet on the step, legs straight, start with heels lowered below the step, end rising onto the toes as high as possible. No text, no letters, no labels, no arrows, no numbers, no logos, no watermark, no other people, no background objects.
```
