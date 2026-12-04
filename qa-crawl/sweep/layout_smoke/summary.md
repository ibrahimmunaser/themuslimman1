# Sweep `layout_smoke`

- Screen: 411 x 731 dp, text scale 1.0
- States captured: 28 (14 screens x 2 languages x 1 themes)
- States with at least one finding: 15

## Findings per check

| Check | Findings | States | Screens |
|---|---|---|---|
| small_tap_target | 17 | 8 | 4 |
| weak_contrast | 14 | 7 | 4 |
| duplicate_global_key | 1 | 1 | 1 |
| overflow_error | 1 | 1 | 1 |
| english_on_screen | 1 | 1 | 1 |

## Grouped findings

| Check | Screen | Detail | Text | Languages | Themes | Example |
|---|---|---|---|---|---|---|
| duplicate_global_key | salah_home | ══╡ EXCEPTION CAUGHT BY WIDGETS LIBRARY ╞════════════════════════ The following assertion was thrown while finalizing the widget tree: Duplicate Globa |  | en | blackGold | salah_home__en__blackGold.png |
| english_on_screen | salah_settings |  | America/New_York | ar | blackGold | salah_settings__ar__blackGold.png |
| overflow_error | tour_step_1 | 20px on the bottom at lib/features/salah/screens/home_screen.dart:429 |  | en | blackGold | tour_step_1__en__blackGold.png |
| small_tap_target | part_free_read | 158x28 | Jump to section | en | blackGold | part_free_read__en__blackGold.png |
| small_tap_target | part_free_read | 126x29 | انتقل إلى قسم | ar | blackGold | part_free_read__ar__blackGold.png |
| small_tap_target | pricing | 73x22 | Privacy Policy | en | blackGold | pricing__en__blackGold.png |
| small_tap_target | pricing | 107x22 | Terms of Use (EULA) | en | blackGold | pricing__en__blackGold.png |
| small_tap_target | pricing | 79x27 | سياسة الخصوصية | ar | blackGold | pricing__ar__blackGold.png |
| small_tap_target | pricing | 74x27 | شروط الاستخدام | ar | blackGold | pricing__ar__blackGold.png |
| small_tap_target | profile_screen | 371x29 | Change Password | en | blackGold | profile_screen__en__blackGold.png |
| small_tap_target | profile_screen | 371x26 | تغيير كلمة المرور | ar | blackGold | profile_screen__ar__blackGold.png |
| small_tap_target | surah_reader_1 | 32x32 | 1 | en | blackGold | surah_reader_1__en__blackGold.png |
| small_tap_target | surah_reader_1 | 339x36 | Tafsir | en | blackGold | surah_reader_1__en__blackGold.png |
| small_tap_target | surah_reader_1 | 32x32 | 2 | en | blackGold | surah_reader_1__en__blackGold.png |
| small_tap_target | surah_reader_1 | 48x1 | Play recitation | en | blackGold | surah_reader_1__en__blackGold.png |
| small_tap_target | surah_reader_1 | 48x1 | Bookmark | en | blackGold | surah_reader_1__en__blackGold.png |
| small_tap_target | surah_reader_1 | 48x1 | Favorite | en | blackGold | surah_reader_1__en__blackGold.png |
| small_tap_target | surah_reader_1 | 32x32 | ١ | ar | blackGold | surah_reader_1__ar__blackGold.png |
| small_tap_target | surah_reader_1 | 339x36 | التفسير | ar | blackGold | surah_reader_1__ar__blackGold.png |
| small_tap_target | surah_reader_1 | 32x32 | ٢ | ar | blackGold | surah_reader_1__ar__blackGold.png |
| weak_contrast | part_free | ratio (ink #b38815 on #52400f, 11px) | Beginning of Revelation | en | blackGold | part_free__en__blackGold.png |
| weak_contrast | part_free | ratio (ink #9a9a9a on #40320e, 13px) | Iqra! — The Night That Changed the World | en | blackGold | part_free__en__blackGold.png |
| weak_contrast | part_free | ratio (ink #ad8315 on #372b0c, 11px) | بداية الوحي | ar | blackGold | part_free__ar__blackGold.png |
| weak_contrast | part_free_quiz | ratio (ink #7a7a7a on #282828, 15px) | Submit Answer | en | blackGold | part_free_quiz__en__blackGold.png |
| weak_contrast | salah_home | ratio (ink #e65100 on #fff3e0, 15px) | One more step for prayer alerts | en | blackGold | salah_home__en__blackGold.png |
| weak_contrast | salah_home | ratio (ink #808080 on #1c1c1c, 11px) | remaining | en | blackGold | salah_home__en__blackGold.png |
| weak_contrast | salah_home | ratio (ink #e65100 on #fff3e0, 15px) | خطوة أخرى لتنبيهات الصلاة | ar | blackGold | salah_home__ar__blackGold.png |
| weak_contrast | salah_home | ratio (ink #808080 on #1c1c1c, 11px) | متبقٍ | ar | blackGold | salah_home__ar__blackGold.png |
| weak_contrast | surah_reader_1 | ratio (ink #828282 on #1c1c1c, 11px) | Tap the verse number to count hasanat | en | blackGold | surah_reader_1__en__blackGold.png |
| weak_contrast | surah_reader_1 | ratio (ink #d9c99f on #806215, 12px) | 7 verses • Meccan | en | blackGold | surah_reader_1__en__blackGold.png |
| weak_contrast | surah_reader_1 | ratio (ink #808080 on #1c1c1c, 13px) | Tafsir | en | blackGold | surah_reader_1__en__blackGold.png |
| weak_contrast | surah_reader_1 | ratio (ink #d6c8a1 on #886816, 12px) | ٧ آية • مكية | ar | blackGold | surah_reader_1__ar__blackGold.png |
| weak_contrast | surah_reader_1 | ratio (ink #808080 on #1c1c1c, 13px) | التفسير | ar | blackGold | surah_reader_1__ar__blackGold.png |
