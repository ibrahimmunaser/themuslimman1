import json, sys
sys.stdout.reconfigure(encoding='utf8')
root = r'C:\Users\abe\Documents\Websites\Seerah\data\i18n'

def load(lang):
    return json.load(open(f'{root}\\{lang}.json', encoding='utf8'))

def save(lang, d):
    json.dump(d, open(f'{root}\\{lang}.json', 'w', encoding='utf8', newline=''), ensure_ascii=False, separators=(',', ':'))

def rep(t, old, new):
    assert t.count(old) == 1, (t.count(old), old[:60])
    return t.replace(old, new)

# ---- es 29: row 4 lost its middle '|' (verse | relevance) and ran into row 5
d = load('es'); p = d['parts']['29']; t = p['briefingText']
t = rep(t, "intencionado'\". Refleja su decisión final de aferrarse a su religión ancestral. || \"No hemos",
           "intencionado'\". | Refleja su decisión final de aferrarse a su religión ancestral. |\n| \"No hemos")
p['briefingText'] = t; save('es', d)

# ---- ur 29: same
d = load('ur'); p = d['parts']['29']; t = p['briefingText']
t = rep(t, "یہ بات مقصود ہے۔\" اپنے آبائی مذہب", "یہ بات مقصود ہے۔\" | اپنے آبائی مذہب")
t = rep(t, "آئینہ دار ہے۔ || \"ہم نے جدید", "آئینہ دار ہے۔ |\n| \"ہم نے جدید")
p['briefingText'] = t; save('ur', d)

# ---- hi 66: Covert Operations row glued to the previous row, quote and pipe swapped
d = load('hi'); p = d['parts']['66']; t = p['briefingText']
t = rep(t, "उरैना रेनेगेड्स |'| गुप्त ऑपरेशन", "उरैना रेनेगेड्स' |\n| गुप्त ऑपरेशन")
p['briefingText'] = t; save('hi', d)

# ---- zh 58: split glued rows; Hatib row has name and action fused
d = load('zh'); p = d['parts']['58']; t = p['briefingText']
t = rep(t, "|哈蒂卜·本·阿比·巴尔塔追击乌特巴", "|哈蒂卜·本·阿比·巴尔塔 |追击乌特巴")
t = rep(t, "夺取了他的马和剑。                                      ||阿卜杜拉赫曼", "夺取了他的马和剑。 |\n|阿卜杜拉赫曼")
p['briefingText'] = t

# ---- zh 56: duplicated/English name fragments inside cells, two rows fused
p = d['parts']['56']; t = p['briefingText']
t = rep(t, "| 奥斯曼·本·阿比·塔尔哈哈姆扎·本·阿卜杜勒·穆塔利卜 |", "| 哈姆扎·本·阿卜杜勒·穆塔利卜 |")
t = rep(t, "| Abu Sa'd bin Abi Talha萨德·本·阿比·瓦卡斯 (Sa'd bin Abi Waqqas) 或阿里·本·阿比·塔利卜 (Ali bin Abi Talib)\n",
           "| 萨德·本·阿比·瓦卡斯 (Sa'd bin Abi Waqqas) 或阿里·本·阿比·塔利卜 (Ali bin Abi Talib) |\n")
t = rep(t, "| 穆萨菲·本·塔尔哈阿西姆·本·塔比特·本·阿比·阿克拉 | Asim bin Thabit bin Abi al-Aqlah\n",
           "| 阿西姆·本·塔比特·本·阿比·阿克拉 |\n")
t = rep(t, "| Al-Jallas bin Talha塔拉·本·乌拜迪拉 (Talhah bin Ubaydillah) 或阿西姆·本·塔比特 (Asim bin Thabit)|阿尔塔·本·沙哈比尔 |阿里·本·阿比·塔利布或哈姆扎·本·阿卜杜勒·穆塔利布 | 阿里·本·阿比·塔利布\n",
           "| 塔拉·本·乌拜迪拉 (Talhah bin Ubaydillah) 或阿西姆·本·塔比特 (Asim bin Thabit) |\n|阿尔塔·本·沙哈比尔 | 阿里·本·阿比·塔利布或哈姆扎·本·阿卜杜勒·穆塔利布 |\n")
p['briefingText'] = t
save('zh', d)
print('ok')
