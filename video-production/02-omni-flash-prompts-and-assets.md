# دليل فيديوهات Omni Flash الخمسة (10 ثوانٍ لكل فيديو) + الصور المرجعية
**الهدف:** توليد 5 لقطات B-Roll سينمائية (إجمالي 50 ثانية) بمستوى أفلام وثائقية عالمية (**16:9، بدون أي نصوص مكتوبة داخل الفيديو** لأن Antigravity هيضيف النصوص والشارتات العربية بحِدّة فائقة في Remotion!).

> **قاعدة ذهبية في التوليد:** حافظ على النسبة **`16:9`** في كل الصور والفيديوهات، واجعل كل الفيديوهات **صامتة (أو سيتولى Antigravity كتم صوتها تلقائيًا)**، وأضف دائمًا في التوجيه عدم وجود نصوص أو شعارات عشوائية (`no text, no subtitles, no watermarks`).

---

## 1. خريطة الصور المرجعية المطلوبة (الموجود في الريبو vs الناقص)

| اسم ملف الفيديو الناتج (يُحفظ في `media/raw/broll/`) | الصورة المرجعية المطلوبة (Start / Ref Frame) | الحالة في الريبو | مكان الاستخدام في المونتاج |
| :--- | :--- | :---: | :--- |
| **`broll_01_farmer_dilemma.mp4`** | `ref_01_farmer_dilemma.png` | ❌ **غير موجودة** *(برومبت توليدها بالأسفل)* | `v1_s1` (أول 9ث: الهوك العاطفي) |
| **`broll_02_lab_to_field_collapse.mp4`** | `ref_02_lab_leaf_start.png` *(و اختياريًا `ref_02_field_leaf_end.png`)* | ❌ **غير موجودة** *(برومبت توليدها بالأسفل)* | `v1_s1` (انهيار `99.35% → 31.4%`) |
| **`broll_03_root_zone_cross_section.mp4`** | `ref_03_soil_cross_section.png` | ❌ **غير موجودة** *(برومبت توليدها بالأسفل)* | `v1_s3` (مجسات العمقين) + `v2_s3` |
| **`broll_04_node_on_tree_field.mp4`** | `hardware/pi-cam-case/images/concept-on-trunk.jpg`<br>*(مرجع إضافي: `concept-field.jpg` و `cad-front.jpg`)* | ✅ **موجودة في الريبو!** | `v1_s4` (بداية التشغيل) + `v2_peshoy` (التثبيت الميداني) |
| **`broll_05_farmer_relief_voiceover.mp4`** | `ref_05_farmer_relief.png`<br>*(مرجع اختياري للشاشة: `presentation/framed/03_dashboard_healthy_ar_light.png`)* | ❌ **غير موجودة** *(برومبت توليدها بالأسفل؛ ومرجع الشاشة موجود ✅)* | `v1_s7` (قفلة الختام العاطفية) + `v2_s4` |

**الخلاصة:** عندك **صورة رئيسية (ومرجعين إضافيين) جاهزة فورًا في الريبو** للفيديو الرابع، ومحتاج تولّد **4 صور مرجعية فقط** (أو 5 لو هتستخدم Start + End Frame للفيديو الثاني) قبل ما تدخل على **Omni Flash**.

---

## 2. برومبتات توليد الصور المرجعية الناقصة (Start Frames — 16:9)
*(تقدر تولّدهم بـ Gemini / Imagen / Nano Banana وتحفظهم بالأسماء الدقيقة دي قبل إدخالهم لـ Omni Flash)*

### الصورة 1: `ref_01_farmer_dilemma.png`
```text
Cinematic documentary still photograph, 16:9 widescreen, golden hour early morning in an Egyptian Nile Delta tomato farm. A realistic middle-aged Egyptian smallholder farmer wearing a simple clean cotton galabeya and a light scarf around his neck, kneeling between rows of tomato plants. He gently holds a slightly wilted, yellowed tomato leaf in his weathered hands, looking at it with quiet concern and hesitation. Dry cracked topsoil and a black drip irrigation tube visible near the base of the plant. Warm directional sunrise backlighting, soft dust motes in the air, shallow depth of field, 35mm cinema lens, natural film grain, ultra-photorealistic, National Geographic documentary look, no text, no watermark.
```

### الصورة 2 (بداية): `ref_02_lab_leaf_start.png`
```text
Ultra-clean scientific macro studio photograph, 16:9 widescreen. A single flawless green tomato leaf centered flat on a sterile pure white laboratory surface under perfectly even, shadowless cold-white studio lighting. Crisp focus from edge to edge, clinical academic dataset aesthetic (PlantVillage style), minimalist composition, high sharpness, no text, no labels, no logos.
```

### الصورة 2 (نهاية — اختيارية لو Omni Flash بيدعم End Frame): `ref_02_field_leaf_end.png`
```text
Candid documentary field macro photograph, 16:9 widescreen. A real tomato leaf still attached to a dense tangled tomato plant outdoors in an Egyptian open field under harsh midday sunlight, strong dappled leaf shadows, fine windblown farm dust on the leaf surface, dry soil and overlapping foliage in the out-of-focus background. High contrast natural daylight, authentic field chaos, photorealistic, no text, no watermark.
```

### الصورة 3: `ref_03_soil_cross_section.png`
```text
Photorealistic cinematic 3D scientific cross-section cutaway visualization, 16:9 widescreen, National Geographic & Apple Keynote aesthetic. A lush green tomato plant growing above ground in sunlit soil, with a clean glass-wall vertical cross-section revealing two distinct soil layers underground: a pale dry cracked topsoil crust (top 5 cm) with a small black capacitive soil moisture sensor probe inserted horizontally, and a rich dark moist root-zone layer deeper down (20 cm) filled with intricate living white tomato roots and a second deeper black capacitive soil probe. Beside the plant stem sits a slim black drip irrigation line with a compact translucent inline water flow meter showing clear sparkling water moving downward to the roots. Dark studio emerald-black background vignette, crisp volumetric lighting, ultra-detailed realistic textures, zero text, zero numbers, zero labels.
```

### الصورة 5: `ref_05_farmer_relief.png`
```text
Cinematic documentary still photograph, 16:9 widescreen, warm golden late-afternoon sunlight in a thriving green Egyptian tomato farm. The same realistic middle-aged Egyptian farmer wearing a clean cotton galabeya, standing calmly among lush healthy green tomato rows with vibrant red-ripening tomatoes. He holds a standard black Android smartphone in his hand, looking at it and listening with a genuine, quiet smile of relief and confidence. Warm sunset rim light, rich natural emerald greens and warm amber highlights, shallow depth of field, 35mm cinema lens, ultra-photorealistic, no readable text on screen, no watermark.
```

---

## 3. البرومبتات العبقرية للـ 5 فيديوهات (Omni Flash — 10 Seconds · 16:9)

### الفيديو 1 — `broll_01_farmer_dilemma.mp4` (10 ثوانٍ)
- **الصورة المرجعية:** `ref_01_farmer_dilemma.png`
- **الإحساس المطلوب:** تعاطف فوري، هدوء سينمائي، وحيرة حقيقية بين الري والرش.

```text
[10-second cinematic documentary shot, 16:9, 30fps, photorealistic National Geographic style, starting from ref_01_farmer_dilemma.png]
Slow, intimate handheld cinema camera push-in (35mm lens, shallow depth of field) starting on a close-up of a weathered Egyptian farmer's hands gently turning a slightly wilted, pale-yellowing tomato leaf in warm golden sunrise light. At second 4, the camera gently tilts up to the farmer's thoughtful, concerned face as he glances down toward the dry cracked soil and black drip-irrigation pipe beside the plant, pausing in quiet hesitation before looking across the sunlit tomato rows. Soft morning breeze subtly moves the surrounding green tomato leaves, delicate dust motes drift through warm golden sunbeams. Natural documentary color grade with rich emerald greens and warm amber light. Smooth, unhurried cinematic motion, zero text, zero UI overlays, zero watermarks.
```

---

### الفيديو 2 — `broll_02_lab_to_field_collapse.mp4` (10 ثوانٍ)
- **الصورة المرجعية:** `ref_02_lab_leaf_start.png` *(+ `ref_02_field_leaf_end.png` كـ End Frame إن أمكن)*
- **الإحساس المطلوب:** صدمة بصرية تشرح في 10 ثوانٍ انهيار الذكاء الاصطناعي عند الخروج من المعمل للحقل!

```text
[10-second high-concept cinematic match-cut transition, 16:9, 30fps, starting from ref_02_lab_leaf_start.png]
Seconds 0 to 3: Ultra-steady overhead macro shot of a single pristine green tomato leaf resting flat on a sterile pure-white laboratory table under cold, perfectly even studio light.
Seconds 3 to 6: Seamless dramatic visual transformation — the sterile white background fractures and dissolves into swirling sunlit air as the camera tilts and pulls smoothly into a real outdoor Egyptian tomato field; harsh golden sunlight, moving wind shadows, and fine farm dust sweep across the exact same leaf, now attached to a living plant surrounded by dense overlapping stems and blurred sunlit soil.
Seconds 6 to 10: Slight realistic handheld wind sway as a brief gust rattles the foliage and momentarily shifts camera focus before settling on the sunlit, dusty leaf in harsh natural contrast. Crisp photorealistic textures, cinematic documentary lighting transition from cold clinical white to intense natural daylight. Zero text, zero numbers, zero digital glitches, zero watermarks.
```

---

### الفيديو 3 — `broll_03_root_zone_cross_section.mp4` (10 ثوانٍ)
- **الصورة المرجعية:** `ref_03_soil_cross_section.png`
- **الإحساس المطلوب:** لقطة «واو» بصرية تشد انتباه لجنة التحكيم — غوص الكاميرا تحت التربة لإظهار عمقين الجذور وعداد التدفق.

```text
[10-second photorealistic scientific cutaway animation, 16:9, 30fps, Apple Keynote × National Geographic style, starting from ref_03_soil_cross_section.png]
Smooth, controlled motorized macro camera vertical glide. Starts for 2 seconds above ground showing a healthy green tomato stem emerging from a dry, sun-cracked topsoil crust beside a slim drip irrigation pipe. From second 2 to 6, the camera smoothly descends below ground level along the clean vertical soil cross-section: clearly revealing the pale dry upper layer holding the first shallow capacitive soil probe, then descending deeper into rich dark moist earth woven with fine white living tomato roots surrounding the second deep soil probe. From second 6 to 10, clear sparkling water droplets visibly pulse through the compact translucent inline flow meter, exit the drip emitter, and percolate gently downward in a soft shimmering moisture wave toward the deep roots while tiny subtle blue-emerald light glints travel along the sensor wires. Ultra-clean macro lighting, razor-sharp soil and root detail, smooth cinematic motion, zero text, zero numbers, zero floating icons.
```

---

### الفيديو 4 — `broll_04_node_on_tree_field.mp4` (10 ثوانٍ)
- **الصورة المرجعية (موجودة بالفعل في الريبو ✅):** `hardware/pi-cam-case/images/concept-on-trunk.jpg` *(ومراجع داعمة: `hardware/pi-cam-case/images/concept-field.jpg` و `cad-front.jpg`)*
- **الإحساس المطلوب:** تحويل صورة العلبة الـ 3D الثابتة إلى لقطة فيلم وثائقي حيّ وكأن العقدة منصوبة فعلًا في الحقل!

```text
[10-second photorealistic hardware documentary reveal, 16:9, 30fps, starting from hardware/pi-cam-case/images/concept-on-trunk.jpg]
Slow, silky smooth cinematic gimbal orbit (subtle 20-degree arc and gentle push-in) around the compact 3D-printed FarmLens Raspberry Pi camera enclosure with its angled rain hood and webbing strap securely mounted high on a textured tree trunk overlooking a sunlit Egyptian tomato field. Warm golden sunlight filters softly through tree branches above, casting gently moving dappled light across the enclosure and a subtle realistic glass reflection across the tiny camera lens aimed downward at the neat rows of green tomato plants below. In the softly blurred background, a light field breeze gently sways the tomato foliage under a clear sunlit sky. Crisp 50mm cinema lens, authentic outdoor lighting, ultra-stable professional hardware commercial feel, preserve exact enclosure geometry, zero text, zero floating holograms, zero watermarks.
```

---

### الفيديو 5 — `broll_05_farmer_relief_voiceover.mp4` (10 ثوانٍ)
- **الصورة المرجعية:** `ref_05_farmer_relief.png` *(مرجع اختياري لألوان التطبيق: `presentation/framed/03_dashboard_healthy_ar_light.png`)*
- **الإحساس المطلوب:** القفلة العاطفية اللي توصل للقلب — طمأنينة الفلاح، ثم ارتفاع الكاميرا (Crane-Up) على حقل طماطم أخضر عامر وقت الغروب.

```text
[10-second uplifting cinematic finale shot, 16:9, 30fps, photorealistic documentary style, starting from ref_05_farmer_relief.png]
Seconds 0 to 4: Intimate medium close-up of the middle-aged Egyptian farmer in his sunlit tomato field during warm golden late-afternoon light; holding his Android smartphone naturally near ear/chest height as if listening to clear voice guidance, a genuine warm smile of relief and pride slowly spreads across his face as he nods gently and looks out over his healthy crops.
Seconds 4 to 10: The camera transitions into a smooth, majestic cinematic crane-up and slow pullback, rising above the farmer to reveal sprawling, vibrant rows of lush healthy green tomato plants bathed in rich golden sunset light stretching across the horizon. Soft warm lens flare, rich botanical emerald greens and golden amber highlights, inspiring documentary finale feel. Zero text, zero watermarks, zero distorted hands or screen text.
```

---

## 4. خطوات التنفيذ السريعة لك (ترتيب ذكي يوفر وقتك)
1. ولّد الـ 4 صور المرجعية (`ref_01`, `ref_02_lab_leaf_start`, `ref_03`, `ref_05`) بنسبة `16:9` وتأكد من خلوّها من أي نصوص.
2. شغّل **Omni Flash** على الـ 5 فيديوهات (10 ثوانٍ لكل فيديو، `16:9`) واحفظها بالأسماء التالية بالضبط داخل `video-studio/media/raw/broll/`:
   - `broll_01_farmer_dilemma.mp4`
   - `broll_02_lab_to_field_collapse.mp4`
   - `broll_03_root_zone_cross_section.mp4`
   - `broll_04_node_on_tree_field.mp4`
   - `broll_05_farmer_relief_voiceover.mp4`
3. بمجرد وضع الملفات وتشغيل `./scripts/render_all.sh`، هيقوم **Antigravity** تلقائيًا بكتم صوتها، مطابقة ألوانها، إضافة شارة `[تصوير توضيحي]`، ومزامنتها على الثانية مع صوتك وصوت بيشوي!
