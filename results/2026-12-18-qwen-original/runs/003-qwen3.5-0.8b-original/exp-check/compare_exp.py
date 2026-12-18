"""Compare the ssm_a tensors (-exp(A_log)) of two GGUF files, and test which exp() results match.

  python3 compare_exp.py PUBLISHER.gguf OURS.gguf [RESULTS.json|RESULTS.jsonl ...]

Prints, for each layer, how many of the 16 values differ and by how many last-bit steps (ULP).
Then, for each set of values computed by exp_probe.py, in how many of the 18 layers they equal
the publisher's and ours. Values are compared as sets per layer, because the converter reorders heads.
Standard library only; needs ggufcheck.py next to it or in ../method/.
"""
import importlib.machinery, json, os, struct, sys, types

here = os.path.dirname(os.path.abspath(__file__))
for cand in (os.path.join(here, "ggufcheck.py"), os.path.join(here, "..", "method", "ggufcheck.py"),
             os.path.join(here, "..", "..", "..", "tools", "ggufcheck.py")):
    if os.path.exists(cand):
        g = types.ModuleType("g"); importlib.machinery.SourceFileLoader("g", cand).exec_module(g); break
else:
    sys.exit("ggufcheck.py not found")


def ssm_a(path):
    r, out = g.read(path, False), {}
    with open(path, "rb") as f:
        for name, t in r["tensors"].items():
            if name.endswith("ssm_a"):
                f.seek(t["begin"]); d = f.read(t["size"])
                out[int(name.split(".")[1])] = list(struct.unpack(f"<{len(d)//4}I", d))
    return out


pub, ours = ssm_a(sys.argv[1]), ssm_a(sys.argv[2])
total = 0
for layer in sorted(pub):
    diff = [abs(a - b) for a, b in zip(pub[layer], ours[layer]) if a != b]
    total += len(diff)
    print(f"blk.{layer}.ssm_a: {len(diff)} of {len(pub[layer])} values differ, max {max(diff, default=0)} ULP")
print(f"total differing values: {total}")
for path in sys.argv[3:]:
    for line in open(path):
        d = json.loads(line)
        if "layers" not in d:
            print(d); continue
        for kind in ("torch", "f64"):
            vals = d["layers"]
            mp = sum(sorted(vals[str(i)][kind]) == sorted(pub[i]) for i in pub)
            mo = sum(sorted(vals[str(i)][kind]) == sorted(ours[i]) for i in ours)
            print(f"{d['torch']:12s} {d['cap']:7s} {kind:5s}: publisher {mp}/18 layers, ours {mo}/18")
