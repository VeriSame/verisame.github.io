#!/usr/bin/env python3
"""Export the tensor list of a published GGUF file and our rebuild, for the charts on the home page.

  export-tensors.py CHECKER PUBLISHED.gguf REBUILT.gguf OUT.json

CHECKER is ggufcheck.py. "same" is true only if shape, type and SHA-256 of the tensor data are all equal.
No model data is exported, only names, types, sizes and hashes.
"""
import importlib.util
import json
import os
import sys

checker, published, rebuilt, out = sys.argv[1:]
sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location("ggufcheck", checker)
g = importlib.util.module_from_spec(spec)
spec.loader.exec_module(g)

a, b = g.read(published)["tensors"], g.read(rebuilt)["tensors"]
if list(a) != list(b):
    sys.exit("the two files do not list the same tensors in the same order; the chart cannot show this yet")
rows = []
for name, x in a.items():
    y = b[name]
    rows.append({
        "name": name,
        "same": all(x[k] == y[k] for k in ("shape", "type", "sha256")),
        "published": {"type": g.TYPES[x["type"]][0], "bytes": x["size"], "sha256": x["sha256"]},
        "rebuilt": {"type": g.TYPES[y["type"]][0], "bytes": y["size"], "sha256": y["sha256"]},
    })
with open(out, "w") as f:
    f.write("[\n" + ",\n".join(json.dumps(r) for r in rows) + "\n]\n")
print(f"{os.path.basename(out)}: {sum(r['same'] for r in rows)}/{len(rows)} the same")
