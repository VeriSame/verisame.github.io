set -e
python3 -m venv /tmp/v >/dev/null
/tmp/v/bin/pip install -q --no-cache-dir numpy safetensors >/dev/null 2>&1
for v in 2.5.1 2.7.1 2.8.0 2.9.1 2.10.0 2.11.0 2.12.1 2.14.1 2.16.0; do
  /tmp/v/bin/pip install -q --no-cache-dir --index-url https://download.pytorch.org/whl/cpu "torch==$v+cpu" >/dev/null 2>&1 || { echo "{\"torch\":\"$v install failed\"}"; continue; }
  /tmp/v/bin/python -I /probe.py || echo "{\"torch\":\"$v probe failed\"}"
done
