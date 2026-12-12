import subprocess, sys
jobs = [('zh', 'new', '15,16'), ('ur', 'new', '15,16'), ('fa', 'new', '16'), ('tr', 'new', '16'),
        ('ru', 'new', '16'), ('hi', 'new', '16'), ('bn', 'new', '16'), ('sw', 'new', '16'),
        ('es', 'new', '16'), ('de', 'new', '16'), ('ms', 'new', '16'), ('id', 'new', '15,16'),
        ('id', 'old', '15,16')]
with open('preview_log_new.txt', 'a', encoding='utf8') as log:
    for lang, mode, parts in jobs:
        r = subprocess.run([sys.executable, 'preview_run.py', lang, mode, parts], capture_output=True)
        log.write((r.stdout + r.stderr).decode('utf8', 'replace')); log.flush()
    log.write('DONE\n')
