# Qwen3VL-2B-Instruct: rebuilt from its published inputs

By Daniel Andrei R. Garcia, working with AI coding agents.\
Rebuilt: 31 December 2026.

This model reads both text and pictures, and Qwen publishes it as two parts. **I checked the language file only, not the separate image part (`mmproj`).**

## Result

I rebuilt Qwen's compressed language file from its full-precision file with llama.cpp's standard settings, and compared it with the published file.

This llama.cpp version can produce the published file. That does not prove that Qwen used this version.

| File | Tensors identical | Metadata identical | Result |
| --- | --- | --- | --- |
| Q4_K_M | 310/310 | 32/32 | **Matched**, whole file |

**Traced to the original model:** Not checked.

## Watch it run

Terminal recordings, with long pauses shortened to 2 seconds.

[Recording: qwen3-vl-2b-setup](recordings/qwen3-vl-2b-setup.cast)

[Recording: qwen3-vl-2b-run1](recordings/qwen3-vl-2b-run1.cast)

[Recording: qwen3-vl-2b-test1](recordings/qwen3-vl-2b-test1.cast)

## What the rebuild used

| | |
| --- | --- |
| Repository | [Qwen/Qwen3-VL-2B-Instruct-GGUF](https://huggingface.co/Qwen/Qwen3-VL-2B-Instruct-GGUF) |
| Revision | `52d6c8ffea26cc873ac5ad116f8631268d7eb503` |
| llama.cpp | `b7610`, commit `c6f0e832da05bd5342e39b0fb1026fcb3b6b8bf2` |
| Disclosed by the publisher | Full-precision file |
| Not disclosed | llama.cpp version (I used b7610) |

```text
089d75c52f4b7ffc56ba998ffc50aae89fcafc755f9e7208aacca281dca6c2ae  published Q4_K_M
089d75c52f4b7ffc56ba998ffc50aae89fcafc755f9e7208aacca281dca6c2ae  rebuilt Q4_K_M

27b80f2e258f8372c9ee3a9b2293bd747cc08b18ed99709b57288cf457c42595  inputs/Qwen3VL-2B-Instruct-F16.gguf
```

## What this does not show

- Anything about the image part (`mmproj`), which was not checked.
- That the model is safe, or how it was trained.
- Who made the published file.
- That the same result would happen on another type of processor.

## Evidence

[`runs/run1/`](https://github.com/VeriSame/verisame.github.io/tree/main/results/2026-12-31-qwen3vl-2b-instruct/runs/run1) holds the comparison, the rebuild log and, in `used/`, the exact script, checker,
settings and build details. Model files are not included. Local folder paths were replaced with `<project>`.

To repeat it, download the same revision and run `verify-gguf.sh setup qwen-qwen3-vl-2b`, then
`verify-gguf.sh rebuild qwen-qwen3-vl-2b NEW_NAME plain`.

## Licences

The model files are Apache 2.0, stated on [Qwen's page](https://huggingface.co/Qwen/Qwen3-VL-2B-Instruct-GGUF/blob/52d6c8ffea26cc873ac5ad116f8631268d7eb503/README.md) at the revision above.

VeriSame's scripts are licensed under the [Apache License 2.0](LICENSE.txt). This text and the results are licensed under
[Creative Commons Attribution 4.0 (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/). © 2026 Daniel Andrei R. Garcia.
