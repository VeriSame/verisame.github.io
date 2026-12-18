import json,re,urllib.request,urllib.parse,collections
from concurrent.futures import ThreadPoolExecutor
import subprocess
def get(u): return subprocess.run(['curl','-4','-gsfL','--max-time','60',u],capture_output=True,check=True).stdout
def lst(extra,limit):
    q='https://huggingface.co/api/models?filter=gguf&sort=downloads&direction=-1&limit=%d&expand[]=siblings&expand[]=downloads&expand[]=gguf%s'%(limit,extra)
    return json.loads(get(q))
full=re.compile(r'(?i)(^|[-_./])(bf16|f16|fp16|f32)([-_.]|$)'); 
def classify(m):
    s=[x['rfilename'] for x in m.get('siblings',[])]
    g=[x for x in s if x.lower().endswith('.gguf') and 'mmproj' not in x.lower() and 'imatrix' not in x.lower()]
    f=[x for x in g if full.search(x)]; im=[x for x in s if 'imatrix' in x.lower()]
    q=[x for x in g if x not in f]
    return g,f,im,q
def card(i):
    try: t=get(f'https://huggingface.co/{i}/raw/main/README.md').decode('utf8','replace')
    except Exception: return None
    m=re.search(r'llama\.cpp[^\n]{0,200}?\b(b\d{4,5})\b',t); return m.group(1) if m else None
for label,extra,n in(('top 200 GGUF repos','',200),('bartowski, top 500','&author=bartowski',500)):
    ms=lst(extra,n); rows=[(m['id'],m.get('downloads'),(m.get('gguf') or {}).get('total'),*classify(m)) for m in ms]
    both=[r for r in rows if r[4] and r[5] and r[6]]; fo=[r for r in rows if r[4] and not r[5] and r[6]]
    with ThreadPoolExecutor(8) as ex: v=dict(zip([r[0] for r in both],ex.map(card,[r[0] for r in both])))
    ok=[r for r in both if v[r[0]]]
    b=collections.Counter()
    for r in ok:
        p=(r[2] or 0)/1e9; b['unknown' if not p else '<=4B' if p<=4 else '4-9B' if p<=9.5 else '9-35B' if p<=36 else '>35B']+=1
    print(f'{label}: got {len(rows)}; full-precision+imatrix {len(both)}; full-precision only {len(fo)}; plus llama.cpp build on card {len(ok)}; sizes {dict(b)}')
    print('  authors:',collections.Counter(r[0].split('/')[0] for r in ok).most_common(6)); print('  e.g.',[(r[0],r[1],round((r[2] or 0)/1e9,1),v[r[0]]) for r in ok[:6]])
    print('  llama.cpp versions needed:',len(set(v[r[0]] for r in ok)))
