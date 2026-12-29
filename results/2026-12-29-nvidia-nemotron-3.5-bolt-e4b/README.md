# NVIDIA-Nemotron-3.5-Bolt-E4B: rebuilt from its published inputs

By Daniel Andrei R. Garcia, working with AI coding agents.\
Rebuilt: 29 December 2026.

## Result

I rebuilt bartowski's compressed file with the compression type of each tensor set one by one, and compared them with the published file.

| File | Tensors identical | Metadata identical | Result |
| --- | --- | --- | --- |
| Q4_K_M | 720/720 | 63/63 | **Matched**, whole file |

**Traced to the original model:** Not checked.

## Watch it run

Terminal recordings, with long pauses shortened to 2 seconds.

[Recording: 2026-12-29-nemotron-run1](recordings/2026-12-29-nemotron-run1.cast)

The next recording is the checker's own test: I changed one bit in a copy of the rebuilt file, and the checker noticed. Its "NO MATCH" is the expected answer.

[Recording: 2026-12-29-nemotron-test1](recordings/2026-12-29-nemotron-test1.cast)

[Recording: 2026-12-28-nemotron-setup](recordings/2026-12-28-nemotron-setup.cast)

## What the rebuild used

| | |
| --- | --- |
| Repository | [bartowski/NVIDIA-Nemotron-3.5-Bolt-E4B-GGUF](https://huggingface.co/bartowski/NVIDIA-Nemotron-3.5-Bolt-E4B-GGUF) |
| Revision | `7a243bc11b80212594a71d2ecddde5798a43e265` |
| llama.cpp | `b11845`, commit `9ff0d7e90f0faaa7c16017e6dcf9cf91c50a100e` |
| Changed source file | bartowski's own `llama-quant.cpp` replaced the one in llama.cpp. Published at tag [`key-3bf8b43e20a68f0b`](https://github.com/bartowski1182/quantization-config/tree/key-3bf8b43e20a68f0b/llama.cpp), SHA-256 `7247df8dd313738cb26a6d6a39852804a36fa32acdc219333fa616b5fd93090d`. I did not test whether the unchanged file gives the same result |
| Folder path | `/models_out/NVIDIA-Nemotron-3.5-Bolt-E4B-GGUF` |
| Disclosed by the publisher | llama.cpp version, full-precision file, calibration file, per-tensor types |
| Not disclosed, read from the file itself | Folder path |

```text
5f0f982d11bc1408783d13e4440b06e6c1e989024ac26f9a2999cb4c496bedcc  published Q4_K_M
5f0f982d11bc1408783d13e4440b06e6c1e989024ac26f9a2999cb4c496bedcc  rebuilt Q4_K_M

d4ecc43055c961b7d1834a8ba8302b94ffc4e56313e41b8d9e25af38ac9bfd7c  inputs/NVIDIA-Nemotron-3.5-Bolt-E4B-bf16.gguf
4b4956ec290199339f307a70a2c94d303786e20e7aea53b987ddd62a6e1434ec  inputs/NVIDIA-Nemotron-3.5-Bolt-E4B-imatrix.gguf
```

## What this does not show

- That the model is safe, or how it was trained.
- Who made the published files.
- That the same result would happen on another type of processor.

## Evidence

[`runs/run1/`](https://github.com/VeriSame/verisame.github.io/tree/main/results/2026-12-29-nvidia-nemotron-3.5-bolt-e4b/runs/run1) holds the comparison, the rebuild log and, in `used/`, the exact script, checker,
settings and build details. Model files are not included. Local folder paths were replaced with `<project>`.

The setup step expects two files from `used/image-build/` under other names, next to the script: `Containerfile` as
`Containerfile.nemotron`, and `llama-quant.cpp` as `verification-targets/lesson-06/bartowski.cpp`. The settings file
goes in `models/` and `ggufcheck.py` in `tools/`.

To repeat it, download the same revision and run `verify-gguf.sh setup bartowski-nemotron-bolt-e4b`, then
`verify-gguf.sh rebuild bartowski-nemotron-bolt-e4b NEW_NAME recipe`.

## Licence

The scripts are licensed under the [Apache License 2.0](LICENSE.txt). This text and the results are licensed under
[Creative Commons Attribution 4.0 (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/). © 2026 Daniel Andrei R. Garcia.
