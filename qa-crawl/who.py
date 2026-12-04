import re, subprocess
dev = 'R5CX433F8BE'

def sh(*a):
    return subprocess.run(['adb', '-s', dev, 'shell', *a], capture_output=True, encoding='utf-8', errors='ignore').stdout or ''

top = [l.strip() for l in sh('dumpsys', 'activity', 'activities').splitlines() if 'topResumedActivity' in l]
print('TOP', top[:1])
sh('uiautomator', 'dump', '/sdcard/uidump.xml')
subprocess.run(['adb', '-s', dev, 'pull', '/sdcard/uidump.xml', 'uidump.xml'], capture_output=True)
xml = open('uidump.xml', encoding='utf-8', errors='ignore').read()
pkg = re.search(r'package="([^"]+)"', xml)
print('PKG', pkg.group(1) if pkg else '?')
for node in xml.split('<node '):
    if 'EditText' not in node:
        continue
    text = re.search(r'text="([^"]*)"', node)
    hint = re.search(r'hint="([^"]*)"', node)
    print('FIELD', (text.group(1) if text else '')[:40], 'HINT', (hint.group(1) if hint else '')[:40])
