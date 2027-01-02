# MiMo-V2.6-Distill-Qwen-9B: rebuilt from its published inputs

By Daniel Andrei R. Garcia, working with AI coding agents.\
Rebuilt: 2 January 2027.

## Result

I rebuilt bartowski's compressed files with the compression type of each tensor set one by one, and compared them with the published files.

| File | Tensors identical | Metadata identical | Result |
| --- | --- | --- | --- |
| Q4_K_M | 427/427 | 46/46 | **Matched**, whole file |

**Traced to the original model:** Not checked.

## Watch it run

Terminal recordings, with long pauses shortened to 2 seconds.

[Recording: mimo-9b-setup](recordings/mimo-9b-setup.cast)

[Recording: mimo-9b-test1](recordings/mimo-9b-test1.cast)

[Recording: mimo-9b-run1](recordings/mimo-9b-run1.cast)

## What the rebuild used

| | |
| --- | --- |
| Repository | [bartowski/MiMo-V2.6-Distill-Qwen-9B-GGUF](https://huggingface.co/bartowski/MiMo-V2.6-Distill-Qwen-9B-GGUF) |
| Revision | `4371da10c84fb26da3592d4cf312d24aa82b7b65` |
| llama.cpp | `b10964`, commit `b29c606e28a01b1bc8c1351026a0fa6e616bf6c4` |
| Changed source file | bartowski's own `llama-quant.cpp`, from tag [`key-93ecba14028d5e4b`](https://github.com/bartowski1182/quantization-config/tree/key-93ecba14028d5e4b/llama.cpp) |
| Folder path | `/models_out/MiMo-V2.6-Distill-Qwen-9B-GGUF` |
| Disclosed by the publisher | llama.cpp version, full-precision file, calibration file, per-tensor types |
| Not disclosed, read from the file itself | Folder path |

```text
4bca6f18c73f72270c7a20c2ea2bea581de8246e318714277120369d34048c81  published Q4_K_M
4bca6f18c73f72270c7a20c2ea2bea581de8246e318714277120369d34048c81  rebuilt Q4_K_M

5e4a50f5e41abb867585bfddd808997bc195bdd8f0df78210cd97ba406dc328e  inputs/MiMo-V2.6-Distill-Qwen-9B-bf16.gguf
946b69b405f8b1efb291fe9caacf4207d7d83fc36e9901478b67edb9f95cc735  inputs/MiMo-V2.6-Distill-Qwen-9B-imatrix.gguf
```

## What this does not show

- That the model is safe, or how it was trained.
- Who made the published files.
- That the same result would happen on another type of processor.

## Evidence

[`runs/run1/`](https://github.com/VeriSame/verisame.github.io/tree/main/results/2027-01-02-mimo-v2.6-distill-qwen-9b/runs/run1) holds the comparison, the rebuild log and, in `used/`, the exact script, checker,
settings and build details. Model files are not included. Local folder paths were replaced with `<project>`.

To repeat it, download the same revision and run `verify-gguf.sh setup bartowski-mimo-v2.6-9b`, then
`verify-gguf.sh rebuild bartowski-mimo-v2.6-9b NEW_NAME recipe`.

## Licence

The scripts are licensed under the [Apache License 2.0](LICENSE.txt). This text and the results are licensed under
[Creative Commons Attribution 4.0 (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/). © 2027 Daniel Andrei R. Garcia.
