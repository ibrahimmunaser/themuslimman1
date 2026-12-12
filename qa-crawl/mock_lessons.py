import json, re, subprocess, sys
from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import urlparse, parse_qs
ROOT = r'C:\Users\abe\Documents\Websites\Seerah'
LANGS = 'id ms zh ru sw es de tr hi ur bn fa'.split()
new, old = {}, {}
for l in LANGS:
    new[l] = json.load(open(f'{ROOT}/data/i18n/{l}.json', encoding='utf8'))['parts']
    raw = subprocess.run(['git', 'show', f'HEAD:data/i18n/{l}.json'], cwd=ROOT, capture_output=True).stdout
    old[l] = json.loads(raw.decode('utf8'))['parts']

class H(BaseHTTPRequestHandler):
    def do_GET(self):
        u = urlparse(self.path)
        q = parse_qs(u.query)
        m = re.match(r'(/old)?/api/part/(\d+)/content', u.path)
        lang = (q.get('lang') or ['en'])[0]
        if not m or lang not in new:
            self.send_response(404); self.end_headers(); return
        try:
            mode = open(ROOT + r'\qa-crawl\mock_mode.txt').read().strip()
        except Exception:
            mode = 'new'
        src = (old if mode == 'old' else new)[lang].get(m.group(2), {})
        body = json.dumps({'briefingText': src.get('briefingText'), 'statementOfFactsText': src.get('statementOfFactsText'),
                           'studyGuideText': src.get('studyGuideText'), 'reportText': None}).encode('utf8')
        self.send_response(200)
        self.send_header('Content-Type', 'application/json; charset=utf-8')
        self.send_header('Content-Length', str(len(body)))
        self.end_headers(); self.wfile.write(body)
    def log_message(self, *a): pass

HTTPServer(('127.0.0.1', 8765), H).serve_forever()
