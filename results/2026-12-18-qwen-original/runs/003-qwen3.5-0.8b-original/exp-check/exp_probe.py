import json, struct, sys, torch, numpy as np
from safetensors import safe_open
f = safe_open("/orig/model.safetensors-00001-of-00001.safetensors", "pt")
names = sorted([n for n in f.keys() if n.endswith("A_log")], key=lambda n: int(n.split(".layers.")[1].split(".")[0]))
out = {}
for n in names:
    t = f.get_tensor(n)
    layer = int(n.split(".layers.")[1].split(".")[0])
    out[layer] = {
        "dtype": str(t.dtype),
        "torch": [struct.unpack("<I", struct.pack("<f", v))[0] for v in (-torch.exp(t.float())).tolist()],
        "numpy": [int(x) for x in (-np.exp(t.float().numpy())).view(np.uint32)],
        "f64": [struct.unpack("<I", struct.pack("<f", v))[0] for v in (-torch.exp(t.double())).float().tolist()],
    }
print(json.dumps({"cap": torch.backends.cpu.get_cpu_capability(), "torch": torch.__version__, "layers": out}))
