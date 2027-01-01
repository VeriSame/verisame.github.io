#!/usr/bin/env python3
"""Compare two GGUF files, or read the per-tensor recipe from one. Standard library only.

  ggufcheck.py recipe  PUBLISHED.gguf OUT.txt
  ggufcheck.py compare PUBLISHED.gguf REBUILT.gguf
  ggufcheck.py tamper  REBUILT.gguf   OUT.gguf      (copy with one bit changed, to test compare)

compare exit codes:
  0  every byte of the two files is identical
  3  all tensors are identical, but the metadata or layout differs (each difference is listed)
  1  at least one tensor differs
  2  error (bad file, unknown type, wrong usage); never a verdict

A tensor is hashed over its exact data, worked out from its type and shape. Padding is checked separately.
"""
import hashlib
import math
import os
import re
import shutil
import struct
import sys

SCALARS = {0: "B", 1: "b", 2: "H", 3: "h", 4: "I", 5: "i", 6: "f", 7: "B",
           10: "Q", 11: "q", 12: "d"}
STRING, ARRAY = 8, 9
# type number: (name, values per block, bytes per block), from ggml.c and ggml-common.h in llama.cpp
TYPES = {0: ("f32", 1, 4), 1: ("f16", 1, 2), 2: ("q4_0", 32, 18), 3: ("q4_1", 32, 20),
         6: ("q5_0", 32, 22), 7: ("q5_1", 32, 24),
         8: ("q8_0", 32, 34), 10: ("q2_k", 256, 84), 11: ("q3_k", 256, 110), 12: ("q4_k", 256, 144),
         13: ("q5_k", 256, 176), 14: ("q6_k", 256, 210), 30: ("bf16", 1, 2)}


def take(f, n):
    if n > os.fstat(f.fileno()).st_size - f.tell():
        raise ValueError("file ends too early")
    data = f.read(n)
    if len(data) != n:
        raise ValueError("file ends too early")
    return data


def number(f, fmt):
    return struct.unpack("<" + fmt, take(f, struct.calcsize("<" + fmt)))[0]


def text(f):
    return take(f, number(f, "Q"))


def value(f, kind):
    """Return the raw bytes of a metadata value, so that comparison is exact."""
    if kind == STRING:
        return text(f)
    if kind == ARRAY:
        inner, count = number(f, "I"), number(f, "Q")
        if inner in SCALARS:
            body = take(f, count * struct.calcsize("<" + SCALARS[inner]))
        elif inner == STRING:
            body = b"".join(struct.pack("<Q", len(s)) + s for s in (text(f) for _ in range(count)))
        else:
            raise ValueError(f"unsupported array type {inner}")
        return struct.pack("<IQ", inner, count) + body
    if kind not in SCALARS:
        raise ValueError(f"unsupported metadata type {kind}")
    return take(f, struct.calcsize("<" + SCALARS[kind]))


def show(entry):
    if entry is None:
        return "(missing)"
    kind, raw = entry
    if kind == STRING:
        return repr(raw.decode("utf-8", "replace")[:150])
    if kind == ARRAY:
        return f"array, {len(raw)} bytes, sha256 {hashlib.sha256(raw).hexdigest()[:16]}"
    return str(struct.unpack("<" + SCALARS[kind], raw)[0])


def data_size(name, kind, shape):
    """Exact number of bytes in a tensor, without padding."""
    if kind not in TYPES:
        raise ValueError(f"tensor {name}: unknown type {kind}; add it to TYPES")
    _, values, size = TYPES[kind]
    if not 1 <= len(shape) <= 4 or 0 in shape or shape[0] % values:
        raise ValueError(f"tensor {name}: shape {shape} is not valid for type {TYPES[kind][0]}")
    return math.prod(shape) // values * size


def feed(f, start, end, *hashers):
    """Pass a byte range to the hashers. Return True if any byte is not zero."""
    f.seek(start)
    used = False
    while start < end:
        chunk = take(f, min(end - start, 1 << 24))
        for h in hashers:
            h.update(chunk)
        used = used or chunk.count(0) != len(chunk)
        start += len(chunk)
    return used


def read(path, hashes=True):
    size = os.path.getsize(path)
    with open(path, "rb") as f:
        if take(f, 4) != b"GGUF":
            raise ValueError(f"{path} is not a GGUF file")
        version, n_tensors, n_meta = number(f, "I"), number(f, "Q"), number(f, "Q")
        if version not in (2, 3):
            raise ValueError(f"unsupported GGUF version {version}")
        meta = {}
        for _ in range(n_meta):
            key = text(f).decode("utf-8")
            kind = number(f, "I")
            if key in meta:
                raise ValueError(f"duplicate metadata key {key}")
            meta[key] = (kind, value(f, kind))
        align = 32
        if "general.alignment" in meta:
            kind, raw = meta["general.alignment"]
            align = struct.unpack("<I", raw)[0] if kind == 4 else 0
            if align == 0 or align % 8:
                raise ValueError("general.alignment is not valid")
        tensors = {}
        for _ in range(n_tensors):
            name = text(f).decode("utf-8")
            shape = tuple(number(f, "Q") for _ in range(number(f, "I")))
            if name in tensors:
                raise ValueError(f"duplicate tensor {name}")
            t = {"shape": shape, "type": number(f, "I"), "offset": number(f, "Q")}
            t["size"] = data_size(name, t["type"], shape)
            tensors[name] = t
        header_end = f.tell()
        start = (header_end + align - 1) // align * align

        # Every tensor must be aligned, inside the file, and not overlap another one.
        at, gaps = start, [(header_end, start)]
        for name, t in sorted(tensors.items(), key=lambda item: item[1]["offset"]):
            begin = t["begin"] = start + t["offset"]
            if t["offset"] % align or begin < at:
                raise ValueError(f"tensor {name}: bad offset {t['offset']}")
            if begin + t["size"] > size:
                raise ValueError(f"tensor {name}: data is cut off by the end of the file")
            gaps.append((at, begin))
            at = begin + t["size"]
        gaps.append((at, size))

        layout = {"GGUF version": version, "bytes after the last tensor": size - at}
        if hashes:
            for t in tensors.values():
                h = hashlib.sha256()
                feed(f, t["begin"], t["begin"] + t["size"], h)
                t["sha256"] = h.hexdigest()
            h = hashlib.sha256()
            used = [feed(f, begin, end, h) for begin, end in gaps if begin < end]
            layout["padding"] = f"NOT all zero, sha256 {h.hexdigest()}" if any(used) else "all zero"
    return {"layout": layout, "meta": meta, "tensors": tensors}


def file_sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        while chunk := f.read(1 << 24):
            h.update(chunk)
    return h.hexdigest()


def recipe(src, out):
    tensors = read(src, hashes=False)["tensors"]
    with open(out, "w") as f:
        for name, t in tensors.items():
            f.write(f"^{re.escape(name)}$={TYPES[t['type']][0]}\n")
    print(f"{len(tensors)} tensor types written to {out}")
    return 0


def tamper(src, out):
    """Copy a file and change one bit in the middle of its largest tensor."""
    name, t = max(read(src, hashes=False)["tensors"].items(), key=lambda item: item[1]["size"])
    if os.path.lexists(out):
        raise ValueError(f"{out} already exists")
    shutil.copyfile(src, out)
    at = t["begin"] + t["size"] // 2
    with open(out, "r+b") as f:
        f.seek(at)
        old = take(f, 1)[0]
        f.seek(at)
        f.write(bytes([old ^ 1]))
    print(f"changed one bit in tensor {name}, at file byte {at}")
    return 0


def compare_layout(a, b):
    """Print every difference that is outside the tensor data and the metadata values."""
    found = []
    for k in a["layout"]:
        if a["layout"][k] != b["layout"][k]:
            found.append((k, a["layout"][k], b["layout"][k]))
    for part in ("meta", "tensors"):
        shared = a[part].keys() & b[part].keys()
        x, y = ([k for k in side[part] if k in shared] for side in (a, b))
        if x != y:
            i = next(i for i in range(len(x)) if x[i] != y[i])
            label = "metadata" if part == "meta" else "tensor"
            found.append((f"{label} order, first at position {i + 1}", x[i], y[i]))
    moved = [n for n in a["tensors"] if n in b["tensors"] and a["tensors"][n]["offset"] != b["tensors"][n]["offset"]]
    if moved:
        n = moved[0]
        found.append((f"position of {len(moved)} tensors, first {n}", a["tensors"][n]["offset"], b["tensors"][n]["offset"]))
    print(f"layout     {'identical' if not found else 'different'}")
    for what, x, y in found:
        print(f"  DIFFERS  {what}\n    published: {x}\n    rebuilt:   {y}")
    return len(found)


def compare(a_path, b_path):
    a_sha, b_sha = file_sha256(a_path), file_sha256(b_path)
    print(f"published  {a_sha}  {os.path.getsize(a_path)} bytes")
    print(f"rebuilt    {b_sha}  {os.path.getsize(b_path)} bytes")
    a, b = read(a_path), read(b_path)

    names = sorted(set(a["tensors"]) | set(b["tensors"]))
    bad = []
    for n in names:
        x, y = a["tensors"].get(n), b["tensors"].get(n)
        if x is None or y is None:
            bad.append((n, "only in " + ("rebuilt" if x is None else "published")))
            continue
        why = [k for k in ("shape", "type", "sha256") if x[k] != y[k]]
        if why:
            bad.append((n, ", ".join(why)))
    print(f"tensors    {len(names) - len(bad)}/{len(names)} identical")
    for n, why in bad[:20]:
        print(f"  DIFFERS  {n}: {why}")
    if len(bad) > 20:
        print(f"  ... and {len(bad) - 20} more")

    keys = sorted(set(a["meta"]) | set(b["meta"]))
    diff = [k for k in keys if a["meta"].get(k) != b["meta"].get(k)]
    print(f"metadata   {len(keys) - len(diff)}/{len(keys)} identical")
    for k in diff:
        print(f"  DIFFERS  {k}\n    published: {show(a['meta'].get(k))}\n    rebuilt:   {show(b['meta'].get(k))}")
    moved = compare_layout(a, b)

    if bad or not names:
        print("RESULT     NO MATCH")
        return 1
    if a_sha == b_sha:
        print("RESULT     MATCH, whole file")
        return 0
    if not diff and not moved:
        raise ValueError("the files differ, but no difference was found; this is a bug in ggufcheck.py")
    print("RESULT     MATCH, tensors only (explain every difference listed above)")
    return 3


COMMANDS = {"recipe": recipe, "compare": compare, "tamper": tamper}

if __name__ == "__main__":
    if len(sys.argv) != 4 or sys.argv[1] not in COMMANDS:
        print(__doc__, file=sys.stderr)
        sys.exit(2)
    try:
        code = COMMANDS[sys.argv[1]](sys.argv[2], sys.argv[3])
    except Exception as e:  # any failure is an error, and must never look like exit code 1
        print(f"RESULT     ERROR, no verdict: {type(e).__name__}: {e}", file=sys.stderr)
        code = 2
    sys.exit(code)
