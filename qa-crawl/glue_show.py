import re, sys
sys.argv = ['x']
exec(open(r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\glue_scan.py', encoding='utf8').read().split('PATS =')[0])
t = data['en'][7]['briefingText']
i = t.find('Allocation')
print(repr(t[i-200:i+300]))
t = data['id'][7]['briefingText']
i = t.find('Alokasi Properti')
print(repr(t[i-200:i+400]))
t = data['ur'][2]['briefingText']
i = t.find('|---')
print(repr(t[i-200:i+700]))
t = data['en'][2]['briefingText']
i = t.find('|---')
print(repr(t[i-200:i+500]))
