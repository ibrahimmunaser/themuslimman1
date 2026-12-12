import re, subprocess, sys
DEV = 'R5CX433F8BE'; PKG = 'com.themuslimman.seerah'
XML = 'shared_prefs/FlutterSharedPreferences.xml'

def run(*a):
    return subprocess.run(['adb', '-s', DEV, *a], capture_output=True)

def set_lang(lang):
    run('shell', 'am', 'force-stop', PKG)
    cur = run('exec-out', 'run-as', PKG, 'cat', XML).stdout.decode('utf8')
    if 'seerah_course_lang' not in cur:
        raise SystemExit('pref not found')
    new = re.sub(r'(name="flutter\.seerah_course_lang">)[a-z]+(<)', r'\g<1>' + lang + r'\g<2>', cur)
    open('prefs_tmp.xml', 'w', encoding='utf8', newline='').write(new)
    run('push', 'prefs_tmp.xml', '/data/local/tmp/prefs_tmp.xml')
    r = run('shell', 'run-as', PKG, 'cp', '/data/local/tmp/prefs_tmp.xml', XML)
    chk = run('exec-out', 'run-as', PKG, 'cat', XML).stdout.decode('utf8')
    m = re.search(r'seerah_course_lang">([a-z]+)<', chk)
    return m.group(1) if m else None, r.stderr.decode()

if __name__ == '__main__':
    print(set_lang(sys.argv[1]))
