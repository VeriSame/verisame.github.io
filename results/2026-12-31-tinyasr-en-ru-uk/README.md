# tinyasr-en-ru-uk: rebuilt from its published inputs

By Daniel Andrei R. Garcia, working with AI coding agents.\
Rebuilt: 31 December 2026.

This is an **unofficial conversion by amx-community**, not Telegram's file. A script repacks Telegram's already compressed speech model, and the Silero voice detector published with it, into one GGUF file.

## Result

I ran the conversion script from 0xShug0/audio.cpp on the inputs named in the published file, and compared the new file with
the published one.

| File | Tensors identical | Metadata identical | Result |
| --- | --- | --- | --- |
| q4_0 | 805/805 | 17/17 | **Matched**, whole file |

These inputs, with the package versions I chose, can produce the published file. That does not prove that the publisher made it this way.

**Traced to the original model:** Not checked: how Telegram compressed its own model.

## Watch it run

Terminal recordings, with long pauses shortened to 2 seconds.

[Recording: tinyasr-setup](recordings/tinyasr-setup.cast)

[Recording: tinyasr-run1](recordings/tinyasr-run1.cast)

[Recording: tinyasr-test1](recordings/tinyasr-test1.cast)

## What the rebuild used

| | |
| --- | --- |
| Published file | [amx-community/TinyASR-GGUF](https://huggingface.co/amx-community/TinyASR-GGUF), revision `56a6230b4e486b5cd00caff028644a8051bc3992` |
| Rebuilt from | [TelegramMessenger/TinyASR](https://huggingface.co/TelegramMessenger/TinyASR/tree/7a22af6ecb5b28aab96afb92be6b528b079a4d7d), revision `7a22af6ecb5b28aab96afb92be6b528b079a4d7d` |
| Rebuilt with | [`tools/gguf/tinyasr_convert.py`](https://github.com/0xShug0/audio.cpp/blob/eea859d8c2a3d0ffa645b37dce913b606e1891db/tools/gguf/tinyasr_convert.py) in 0xShug0/audio.cpp, commit `eea859d8c2a3d0ffa645b37dce913b606e1891db` |
| Disclosed by the publisher | Telegram's file and revision, voice detector, input hashes, conversion script |
| Not disclosed | Python and package versions (I chose them) |

```text
fa6d7c140a25c94cab5e18c03753485dd247c9e77c0331978b0a4a6e646ae3ae  published q4_0
fa6d7c140a25c94cab5e18c03753485dd247c9e77c0331978b0a4a6e646ae3ae  rebuilt q4_0

5215d4e6c90b9c119f1267862d83833ba5b6ea9c28c5df4ebefe4265e26f2f53  packed/en-ru-uk.tzf.gz
78ab8bfdf294829dcc804ec9403283bb9ce4e69483ea59812c49ea5934b7ee69  inputs/en-ru-uk.tzf
4f4fd094f7d05a852d037c5c190c91fd2c0b87047f4f788da63ad7322e7fbc13  packed/silero_vad.onnx.gz
f6f4407b41e05e277e7f5cfd9b9ae957b1dfe763c6076a934734c0b448e09b31  inputs/silero_vad.onnx
8e64d4cf0345b9ff947fc8f0113d7d6c99a648d1bdc2991823cce914162309ab  source/tools/gguf/tinyasr_convert.py
ca8ad3d171a4937a057eec9afb811094a2de1f29ea9141a1b2d16c18cbe87e9d  source/model_specs/tinyasr.json
```

## Every attempt

- **`run1`:** Whole file matched; 805 of 805 tensors identical. Versions: Python 3.12.3, gguf==0.19.0, numpy==2.5.5, onnx==1.24.0. Reason: not recorded.
- **`run2`:** Whole file matched; 805 of 805 tensors identical. Versions: Python 3.12.3, gguf==0.19.0, numpy==2.5.5, onnx==1.24.0. Reason: not recorded.

## What this does not show

- That the model is safe.
- How Telegram trained or compressed the model.
- How accurate the model is.
- Who made the published file.
- That the same result would happen on another type of processor.

## Evidence

[`runs/`](https://github.com/VeriSame/verisame.github.io/tree/main/results/2026-12-31-tinyasr-en-ru-uk/runs) holds every attempt: its logs, its comparison if it got that far and, in `used/`, the exact script, checker,
settings and build details. Model files are not included. Local folder paths were replaced with `<project>`.

To repeat it, run `verify-convert.sh setup amx-tinyasr-en-ru-uk`, then `verify-convert.sh rebuild amx-tinyasr-en-ru-uk NEW_NAME`.

## Licences

- **The GGUF file:** GPL-3.0, stated on [amx-community's page](https://huggingface.co/amx-community/TinyASR-GGUF/blob/56a6230b4e486b5cd00caff028644a8051bc3992/README.md) at the revision above.
- **Telegram's model:** GPL-3.0, stated on [Telegram's page](https://huggingface.co/TelegramMessenger/TinyASR/blob/7a22af6ecb5b28aab96afb92be6b528b079a4d7d/README.md) at the revision above. When checked on 31 December 2026, the [current page](https://huggingface.co/TelegramMessenger/TinyASR) said Apache 2.0.
- **Silero voice detector:** MIT, stated on both pages.

VeriSame's scripts are licensed under the [Apache License 2.0](LICENSE.txt). This text and the results are licensed under
[Creative Commons Attribution 4.0 (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/). © 2026 Daniel Andrei R. Garcia.
