"""Third batch of phrases from the Salah QA audit: the Qiyam call screen's own
supporting line (it used to borrow Isha's). Order: ar fr es de tr ur id ms hi bn
fa ru zh sw. Re-runnable."""
import io
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PATH = os.path.join(ROOT, 'lib', 'l10n', 'salah_phrases_extra.dart')

P = {
    'Rise while the world sleeps. Your Lord is near.': [
        'قم والعالم نائم. ربك قريب.',
        'Levez-vous pendant que le monde dort. Votre Seigneur est proche.',
        'Levántate mientras el mundo duerme. Tu Señor está cerca.',
        'Steh auf, während die Welt schläft. Dein Herr ist nah.',
        'Dünya uyurken kalk. Rabbin yakındır.',
        'اٹھو جب دنیا سو رہی ہے۔ تمہارا رب قریب ہے۔',
        'Bangunlah saat dunia terlelap. Tuhanmu dekat.',
        'Bangunlah ketika dunia sedang lena. Tuhanmu dekat.',
        'उठो, जब दुनिया सो रही है। तुम्हारा रब क़रीब है।',
        'জেগে ওঠো, যখন দুনিয়া ঘুমিয়ে আছে। তোমার রব কাছেই আছেন।',
        'برخیز، وقتی دنیا خواب است. پروردگارت نزدیک است.',
        'Встань, пока мир спит. Твой Господь близок.',
        '趁世界沉睡时起身吧，你的主就在近处。',
        'Amka ulimwengu ungali umelala. Mola wako yu karibu.',
    ],
}

def lit(s):
    return "'" + s.replace('\\', '\\\\').replace("'", "\\'").replace('$', '\\$') + "'"


text = io.open(PATH, encoding='utf-8', newline='').read()
nl = '\r\n' if '\r\n' in text else '\n'
marker = 'const Map<String, List<String>> extraPhrases = {' + nl
assert marker in text, 'marker not found'
block = ''
for key, vals in P.items():
    assert len(vals) == 14, key
    if f"  {lit(key)}: [" in text:
        continue
    block += f'  {lit(key)}: [' + nl + ''.join(f'    {lit(v)},' + nl for v in vals) + '  ],' + nl
text = text.replace(marker, marker + block, 1)
io.open(PATH, 'w', encoding='utf-8', newline='').write(text)
print('added', sum(1 for k in P if f"  {lit(k)}: [" in text), 'phrases')

