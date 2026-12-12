import json, sys
sys.stdout.reconfigure(encoding='utf8')
f = r'C:\Users\abe\Documents\Websites\Seerah\data\i18n\id.json'
d = json.load(open(f, encoding='utf8'))
p = d['parts']['11']
L = p['briefingText'].split('\n')
assert L[:6] == ['', '', '## Ringkasan', '', '', ''], L[:6]
assert L[6].startswith('1. The Agreed-Upon Lineage') and L[8].startswith('3. The Historical Lineage')
new_head = [
    '# Silsilah Nabi Muhammad ﷺ: Analisis Kepastian Nasab',
    '',
    '## Ringkasan',
    '',
    'Para ulama Sīrah dan nasab menggambarkan silsilah Nabi Muhammad ﷺ dalam tiga tingkatan berdasarkan tingkat kepastiannya:',
    '',
    '1. Silsilah yang Disepakati (Muhammad ﷺ hingga Adnan): Ditegaskan secara luas oleh para ulama nasab dan diperlakukan sebagai rantai yang mapan.',
    L[7],
    '3. Silsilah Historis (Ibrahim hingga Adam): Diambil dari sejarah dan kitab-kitab terdahulu yang diriwayatkan; tidak diperlakukan sebagai daftar yang tepat atau sepenuhnya terautentikasi.',
]
p['briefingText'] = '\n'.join(new_head + L[9:])
json.dump(d, open(f, 'w', encoding='utf8', newline=''), ensure_ascii=False, separators=(',', ':'))
print('\n'.join(p['briefingText'].split('\n')[:12]))
