import re,collections,json
src=open('count.py').read(); exec(src[:src.index("for label,extra,n")])
pat=re.compile(r'(?is)Using\s+<a[^>]*llama\.cpp/?"[^>]*>llama\.cpp</a>\s+release\s+<a[^>]*>(b\d{4,5})</a>\s+for\s+quantization')
def card2(i):
    try: m=pat.search(get(f'https://huggingface.co/{i}/raw/main/README.md').decode('utf8','replace')); return m.group(1) if m else 'no'
    except Exception: return 'ERR'
for lab,ex,n in(('top200','',200),('bartowski500','&author=bartowski',500)):
    ms=lst(ex,n); rows=[(m['id'],(m.get('gguf') or {}).get('total') or 0,*classify(m)) for m in ms]; both=[r for r in rows if r[3] and r[4] and r[5]]
    with ThreadPoolExecutor(6) as e: v=dict(zip([r[0] for r in both],e.map(card2,[r[0] for r in both])))
    ok=[r for r in both if re.match('b',v[r[0]])]
    print(lab,len(rows),'inputs',len(both),'strict ok',len(ok),'| errors',sum(x=='ERR' for x in v.values()),'| <=35B',sum(0<r[1]<=36e9 for r in ok),'<=9.5B',sum(0<r[1]<=9.5e9 for r in ok),'| versions',len({v[r[0]] for r in ok}))
    if lab=='top200':
        for r in ok: print('  ',r[0],round(r[1]/1e9,1),v[r[0]])
        dl=sorted(m['downloads'] for m in ms); print('  downloads: min',dl[0],'max',dl[-1])
