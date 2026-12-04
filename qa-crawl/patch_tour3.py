import io

ROOT = r'c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app\lib'


def load(rel):
    return io.open(ROOT + '\\' + rel, encoding='utf-8').read()


def save(rel, s):
    io.open(ROOT + '\\' + rel, 'w', encoding='utf-8', newline='').write(s)


def rep(s, a, b, n=1):
    assert s.count(a) == n, (a[:70], s.count(a))
    return s.replace(a, b)


# keys
p = r'features\tour\app_tour.dart'
s = load(p)
s = rep(s, '  static final prayers = GlobalKey();',
        '  static final prayers = GlobalKey();\n  static final nextPrayer = GlobalKey();')
save(p, s)

p = r'features\salah\screens\home_screen.dart'
s = load(p)
s = rep(s, '''          _NextPrayerCard(
            controller: controller,
            room: room,
            compact: compact,
          ),''', '''          KeyedSubtree(
            key: AppTourTargets.nextPrayer,
            child: _NextPrayerCard(
              controller: controller,
              room: room,
              compact: compact,
            ),
          ),''')
save(p, s)

p = r'features\tour\tour_film.dart'
s = load(p)
s = rep(s, '  static const _stops = 24;', '  static const _stops = 26;')
s = rep(s, '''      await _spot(
        AppTourTargets.prayers,
        'Alerts',''', '''      await _spot(
        AppTourTargets.nextPrayer,
        'Next Prayer',
        'The next prayer and the time left until it.',
        '/salah',
        const Duration(milliseconds: 1500),
      );
      await _spot(
        AppTourTargets.prayers,
        'Today',
        'Every prayer time for today, with Duha and Qiyam.',
        '/salah',
        const Duration(milliseconds: 1600),
      );
      await _spot(
        AppTourTargets.prayers,
        'Alerts',''')
s = rep(s, '''        const Duration(milliseconds: 2100),
        trailing: true,''', '''        const Duration(milliseconds: 1800),
        trailing: true,''')
s = rep(s, '''          'Full Quran',
          'Every surah and juz, right where you left off.',
        ),
      ], hold: page);''', '''          'Full Quran',
          'One continuous page, surah after surah.',
        ),
      ], hold: const Duration(milliseconds: 2000));''')
s = rep(s, '''        TourCue(
          Duration.zero,
          'Tap the verse number',
          'That counts the verse and its hasanat.',
        ),
        TourCue(
          Duration(milliseconds: 2100),
          'Side by side',
          'Arabic beside the meaning.',
        ),''', '''        TourCue(
          Duration.zero,
          'Up and down',
          'One verse per card. Tap the number to count its hasanat.',
        ),
        TourCue(
          Duration(milliseconds: 2500),
          'Side by side',
          'Arabic beside the meaning.',
        ),''')

# live tracking of the ring
s = rep(s, '''class _TourFilmState extends ConsumerState<TourFilm> {''',
        '''class _TourFilmState extends ConsumerState<TourFilm>
    with SingleTickerProviderStateMixin {''')
s = rep(s, '''  var _spotTrailing = false;
''', '''  var _spotTrailing = false;

  /// Follows the ringed widget every frame, so the ring stays on it when
  /// the page scrolls or its content loads and moves.
  late final Ticker _follow;
  Rect? _lastRect;
  var _spotSince = DateTime.now();
''')
s = rep(s, '''    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  @override
  void dispose() {
    _closed = true;
    super.dispose();''', '''    _follow = createTicker((_) {
      if (_note == null || _spotKey == null) return;
      final now = _spotRect();
      if (now != _lastRect) setState(() {});
    })..start();
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  @override
  void dispose() {
    _closed = true;
    _follow.dispose();
    super.dispose();''')
s = rep(s, '''      _cover = false;
      _spotKey = key;''', '''      _cover = false;
      _spotSince = DateTime.now();
      _spotKey = key;''')
s = rep(s, '''    var hole = _spotRect();
''', '''    var hole = _spotRect();
    _lastRect = hole;
    // Glide only when moving to a new target. After that, stay locked on.
    final gliding =
        DateTime.now().difference(_spotSince) <
        const Duration(milliseconds: 420);
''')
s = rep(s, '''                      duration: const Duration(milliseconds: 320),''',
        '''                      duration: gliding
                          ? const Duration(milliseconds: 300)
                          : Duration.zero,''')
s = rep(s, '''        Radius.circular(math.min(16, box.shortestSide / 2)),''',
        '''        Radius.circular(math.min(20, box.shortestSide / 2)),''')
if "import 'package:flutter/scheduler.dart';" not in s:
    s = rep(s, "import 'package:flutter/rendering.dart';",
            "import 'package:flutter/rendering.dart';\nimport 'package:flutter/scheduler.dart';")
save(p, s)

# reader timing: tap at 1.1s, side by side at 2.5s, confetti, close
p = r'features\salah\screens\surah_reader_screen.dart'
s = load(p)
s = rep(s, '''    await Future<void>.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;
    setState(() => _readThisSession.add(1));
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;
    setState(() => _sideBySide = true);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    _confetti.play();
    await Future<void>.delayed(const Duration(milliseconds: 1100));''', '''    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;
    setState(() => _readThisSession.add(1));
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    setState(() => _sideBySide = true);
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    _confetti.play();
    await Future<void>.delayed(const Duration(milliseconds: 1000));''')
save(p, s)

# translations: ar, fr, es, de, tr, ur, id, ms, hi, bn, fa, ru, zh, sw
NEW = {
    'The next prayer and the time left until it.': [
        'الصلاة القادمة والوقت المتبقي لها.',
        'La prochaine prière et le temps restant avant elle.',
        'La próxima oración y el tiempo que falta para ella.',
        'Das nächste Gebet und die verbleibende Zeit bis dahin.',
        'Sıradaki namaz ve ona kalan süre.',
        'اگلی نماز اور اس میں باقی وقت۔',
        'Salat berikutnya dan sisa waktu menujunya.',
        'Solat seterusnya dan baki masa sebelum masuk waktunya.',
        'अगली नमाज़ और उसमें बचा हुआ समय।',
        'পরবর্তী নামাজ ও তার বাকি সময়।',
        'نماز بعدی و زمان باقی‌مانده تا آن.',
        'Следующий намаз и время, оставшееся до него.',
        '下一次礼拜以及距离它的剩余时间。',
        'Swala inayofuata na muda uliobaki kuifikia.',
    ],
    'Every prayer time for today, with Duha and Qiyam.': [
        'كل أوقات صلاة اليوم، مع الضحى والقيام.',
        'Tous les horaires de prière du jour, avec Duha et Qiyam.',
        'Todos los horarios de oración de hoy, con Duha y Qiyam.',
        'Alle Gebetszeiten für heute, mit Duha und Qiyam.',
        'Bugünün tüm namaz vakitleri, Duha ve Kıyam ile.',
        'آج کی تمام نمازوں کے اوقات، چاشت اور قیام کے ساتھ۔',
        'Semua waktu salat hari ini, dengan Duha dan Qiyam.',
        'Semua waktu solat hari ini, dengan Duha dan Qiyam.',
        'आज की सभी नमाज़ों के समय, चाश्त और क़ियाम के साथ।',
        'আজকের সব নামাজের সময়, দুহা ও কিয়ামসহ।',
        'همه اوقات نماز امروز، همراه با ضحی و قیام.',
        'Все времена намаза на сегодня, с Духа и Кыямом.',
        '今天所有的礼拜时间，包括杜哈拜和夜间拜。',
        'Nyakati zote za swala za leo, pamoja na Dhuha na Qiyam.',
    ],
    'One continuous page, surah after surah.': [
        'صفحة واحدة متصلة، سورة بعد سورة.',
        'Une page continue, sourate après sourate.',
        'Una página continua, sura tras sura.',
        'Eine durchgehende Seite, Sure für Sure.',
        'Kesintisiz tek sayfa, sure sure.',
        'ایک مسلسل صفحہ، سورت کے بعد سورت۔',
        'Satu halaman bersambung, surah demi surah.',
        'Satu halaman bersambung, surah demi surah.',
        'एक लगातार पन्ना, सूरह के बाद सूरह।',
        'একটানা এক পাতা, সূরার পর সূরা।',
        'یک صفحه پیوسته، سوره پس از سوره.',
        'Одна непрерывная страница, сура за сурой.',
        '一页连续的经文，一章接一章。',
        'Ukurasa mmoja unaoendelea, sura baada ya sura.',
    ],
    'One verse per card. Tap the number to count its hasanat.': [
        'آية في كل بطاقة. اضغط على الرقم لاحتساب حسناتها.',
        'Un verset par carte. Touchez le numéro pour compter ses hasanat.',
        'Un versículo por tarjeta. Toca el número para contar sus hasanat.',
        'Ein Vers pro Karte. Tippe auf die Nummer, um seine Hasanat zu zählen.',
        'Her kartta bir ayet. Hasenatını saymak için numaraya dokunun.',
        'ہر کارڈ پر ایک آیت۔ اس کی حسنات شمار کرنے کے لیے نمبر پر ٹیپ کریں۔',
        'Satu ayat per kartu. Ketuk nomornya untuk menghitung hasanatnya.',
        'Satu ayat setiap kad. Ketik nombornya untuk mengira hasanatnya.',
        'हर कार्ड पर एक आयत। उसकी हसनात गिनने के लिए नंबर पर टैप करें।',
        'প্রতি কার্ডে একটি আয়াত। তার হাসানাত গুনতে নম্বরে ট্যাপ করুন।',
        'هر کارت یک آیه. برای شمردن حسنات آن روی شماره بزنید.',
        'Один аят на карточке. Нажмите на номер, чтобы засчитать его хасанаты.',
        '每张卡片一节经文。点按编号即可计入其善功。',
        'Aya moja kwa kila kadi. Gusa nambari ili kuhesabu hasanati zake.',
    ],
}


def q(text):
    return "'" + text.replace('\\', '\\\\').replace("'", "\\'") + "'"


p = r'l10n\salah_phrases_extra.dart'
s = load(p)
anchor = "  // The short captions of the faster automated tour.\n"
assert s.count(anchor) == 1
out = ''
for key, vals in NEW.items():
    assert len(vals) == 14
    assert ('\n  ' + q(key) + ': [') not in s
    out += '  ' + q(key) + ': [\n' + ''.join('    ' + q(v) + ',\n' for v in vals) + '  ],\n'
s = s.replace(anchor, anchor + out)
save(p, s)
print('ok')
