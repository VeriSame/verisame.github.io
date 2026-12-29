# gemma-3-1b-it: rebuilt from its published inputs

By Daniel Andrei R. Garcia, working with AI coding agents.\
Rebuilt: 29 December 2026.

## Result

I rebuilt ggml-org's compressed files with llama.cpp's standard settings, and compared them with the published files.

| File | Tensors identical | Metadata identical | Result |
| --- | --- | --- | --- |
| Q4_K_M | 340/340 | 38/38 | **Matched**, whole file |

**Traced to the original model:** Not checked.

## Watch it run

Terminal recordings, with long pauses shortened to 2 seconds.

[Recording: gemma-3-1b-run1](recordings/gemma-3-1b-run1.cast)

[Recording: gemma-3-1b-setup-2](recordings/gemma-3-1b-setup-2.cast)

[Recording: gemma-3-1b-test1](recordings/gemma-3-1b-test1.cast)

## What the rebuild used

| | |
| --- | --- |
| Repository | [ggml-org/gemma-3-1b-it-GGUF](https://huggingface.co/ggml-org/gemma-3-1b-it-GGUF) |
| Revision | `f9c28bcd85737ffc5aef028638d3341d49869c27` |
| llama.cpp | `b7610`, commit `c6f0e832da05bd5342e39b0fb1026fcb3b6b8bf2` |
| Disclosed by the publisher | Full-precision file |
| Not disclosed | llama.cpp version (I used b7610) |

```text
8ccc5cd1f1b3602548715ae25a66ed73fd5dc68a210412eea643eb20eb75a135  published Q4_K_M
8ccc5cd1f1b3602548715ae25a66ed73fd5dc68a210412eea643eb20eb75a135  rebuilt Q4_K_M

05bd381a5f45611ce53f4fdcc6641cf6cec68c3091d74e8a32ea591f062d3fc5  inputs/gemma-3-1b-it-f16.gguf
```

## What this does not show

- That the model is safe, or how it was trained.
- Who made the published files.
- That the same result would happen on another type of processor.

## Evidence

[`runs/run1/`](https://github.com/VeriSame/verisame.github.io/tree/main/results/2026-12-29-gemma-3-1b-it/runs/run1) holds the comparison, the rebuild log and, in `used/`, the exact script, checker,
settings and build details. Model files are not included. Local folder paths were replaced with `<project>`.

To repeat it, download the same revision and run `verify-gguf.sh setup ggml-org-gemma-3-1b`, then
`verify-gguf.sh rebuild ggml-org-gemma-3-1b NEW_NAME plain`.

## Licence

The scripts are licensed under the [Apache License 2.0](LICENSE.txt). This text and the results are licensed under
[Creative Commons Attribution 4.0 (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/). © 2026 Daniel Andrei R. Garcia.
