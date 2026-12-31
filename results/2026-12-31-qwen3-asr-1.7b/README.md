# Qwen3-ASR-1.7B: rebuilt from its published inputs

By Daniel Andrei R. Garcia, working with AI coding agents.\
Rebuilt: 31 December 2026.

This model turns speech into text, and ggml-org publishes it as two parts. **I checked the language file only, not the separate audio part (`mmproj`).**

## Result

I rebuilt ggml-org's compressed language file from its full-precision file, and compared it with the published file.

ggml-org records how it made this file: its [conversion log](https://huggingface.co/ggml-org/Qwen3-ASR-1.7B-GGUF/blob/3b2c29585c2180452ccb14d3b6b58127f352400d/convert.log) gives the llama.cpp commit, the compiler and the exact command, and its [conversion script](https://github.com/ggml-org/convert/blob/620c4f44403da6ea548dcf143c1141e95a0593e8/convert.sh) (the version from the same day) shows how it builds llama.cpp. I used the same commit and the same compression command. My build differed slightly: GCC 13.3.0 instead of their 14.2.0, and a few different build options.

| File | Tensors identical | Metadata identical | Result |
| --- | --- | --- | --- |
| Q8_0 | 311/311 | 31/31 | **Matched**, whole file |

**Traced to the original model:** Not checked.

## Watch it run

Terminal recordings, with long pauses shortened to 2 seconds.

[Recording: qwen3-asr-1.7b-setup](recordings/qwen3-asr-1.7b-setup.cast)

[Recording: qwen3-asr-1.7b-run1](recordings/qwen3-asr-1.7b-run1.cast)

[Recording: qwen3-asr-1.7b-test1](recordings/qwen3-asr-1.7b-test1.cast)

## What the rebuild used

| | |
| --- | --- |
| Repository | [ggml-org/Qwen3-ASR-1.7B-GGUF](https://huggingface.co/ggml-org/Qwen3-ASR-1.7B-GGUF) |
| Revision | `3b2c29585c2180452ccb14d3b6b58127f352400d` |
| llama.cpp | `b12614`, commit `b019be0c86e8adaf8b46627c091c24c1597b95f9` |
| Disclosed by the publisher | Full-precision file, original model revision, llama.cpp commit, compiler version, build script, commands |
| Not disclosed | Nothing we needed for this step |

```text
cd5f5ce9d7c9c03ff47d54d7f2726e63a39e61e3001640c5d08b6e4d3aed1e6d  published Q8_0
cd5f5ce9d7c9c03ff47d54d7f2726e63a39e61e3001640c5d08b6e4d3aed1e6d  rebuilt Q8_0

c6036bc325eb012b59695500cbd439f0128b6f8cc2b845bb23a4f02f836b0196  inputs/Qwen3-ASR-1.7B-BF16.gguf
```

## What this does not show

- Anything about the audio part (`mmproj`), which was not checked.
- That the full-precision file matches Qwen's original model, which was not checked.
- That the model is safe, or how it was trained.
- Who made the published file.
- That the same result would happen on another type of processor.

## Evidence

[`runs/run1/`](https://github.com/VeriSame/verisame.github.io/tree/main/results/2026-12-31-qwen3-asr-1.7b/runs/run1) holds the comparison, the rebuild log and, in `used/`, the exact script, checker,
settings and build details. Model files are not included. Local folder paths were replaced with `<project>`.

To repeat it, download the same revision and run `verify-gguf.sh setup ggml-org-qwen3-asr-1.7b`, then
`verify-gguf.sh rebuild ggml-org-qwen3-asr-1.7b NEW_NAME plain`.

## Licences

The model files are Apache 2.0, stated on [ggml-org's page](https://huggingface.co/ggml-org/Qwen3-ASR-1.7B-GGUF/blob/3b2c29585c2180452ccb14d3b6b58127f352400d/README.md) at the revision above.

VeriSame's scripts are licensed under the [Apache License 2.0](LICENSE.txt). This text and the results are licensed under
[Creative Commons Attribution 4.0 (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/). © 2026 Daniel Andrei R. Garcia.
