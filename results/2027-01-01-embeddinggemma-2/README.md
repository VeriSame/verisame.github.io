# embeddinggemma-2: rebuilt from its published inputs

By Daniel Andrei R. Garcia, working with AI coding agents.\
Rebuilt: 1 January 2027.

This model turns text, images and sound into lists of numbers that capture their meaning, so that software can find similar items. Google made it. ggml-org publishes it as four GGUF files: a text part and an image and audio part (`mmproj`), each in full precision and compressed.

## Result

**I rebuilt all four files, starting from Google's original model. Every one is identical to the published file, byte for byte.**

| File | Made from | Tensors identical | Metadata identical | Result |
| --- | --- | --- | --- | --- |
| `embeddinggemma-2-BF16.gguf` | Google's original | 413/413 | 46/46 | **Matched**, whole file |
| `embeddinggemma-2-Q8_0.gguf` | the file above | 413/413 | 46/46 | **Matched**, whole file |
| `mmproj-embeddinggemma-2-BF16.gguf` | Google's original | 963/963 | 31/31 | **Matched**, whole file |
| `mmproj-embeddinggemma-2-Q8_0.gguf` | Google's original | 963/963 | 31/31 | **Matched**, whole file |

I made the three files that come straight from Google's original twice, with the same result.

ggml-org records how it made these files: its [conversion log](https://huggingface.co/ggml-org/embeddinggemma-2-GGUF/blob/6ea3e3a309d12a4779cfda98b8c19800d2d5da71/convert.log) gives the llama.cpp commit, the compiler and the exact commands, and its [source record](https://huggingface.co/ggml-org/embeddinggemma-2-GGUF/blob/6ea3e3a309d12a4779cfda98b8c19800d2d5da71/.src_sha) gives the revision of Google's model. I used the same ones, with these differences:

- **Python packages:** I followed ggml-org's [requirements file](https://github.com/ggml-org/convert/blob/c31aceec8aa275e55092bb9735d067962ad39b46/requirements.txt), in the newest version from before the upload. Where it leaves a version open, such as PyTorch, I chose the newest one from before the upload.
- **Python and compiler:** Python 3.12.3, where its [job script](https://github.com/ggml-org/convert/blob/c31aceec8aa275e55092bb9735d067962ad39b46/hf-job.sh) uses 3.11, and GCC 13.3.0 instead of 14.2.0.

## Watch it run

Terminal recordings, with long pauses shortened to 2 seconds.

[Recording: embeddinggemma-2-setup](recordings/embeddinggemma-2-setup.cast)

[Recording: embeddinggemma-2-test1](recordings/embeddinggemma-2-test1.cast)

[Recording: embeddinggemma-2-original-run1](recordings/embeddinggemma-2-original-run1.cast)

[Recording: embeddinggemma-2-run1](recordings/embeddinggemma-2-run1.cast)

## What the rebuild used

| | |
| --- | --- |
| Original model | [google/embeddinggemma-2](https://huggingface.co/google/embeddinggemma-2/tree/f9972ac22e696a105c482202646979e33e4b5a1e), revision `f9972ac22e696a105c482202646979e33e4b5a1e` |
| Repository | [ggml-org/embeddinggemma-2-GGUF](https://huggingface.co/ggml-org/embeddinggemma-2-GGUF) |
| Revision | `6ea3e3a309d12a4779cfda98b8c19800d2d5da71` |
| llama.cpp | `b12030`, commit `a91eab67d8389d979d29fdf6633b2edd0718eb4b` |
| Disclosed by the publisher | Full-precision file, original model revision, llama.cpp commit, compiler version, commands, main Python packages |
| Not disclosed | Exact version of some Python packages, such as PyTorch |

```text
Published and rebuilt, the same hash for both:
68bae29d62fb8c7d23e98d21fd4662753ddd636e6b62b8a70dfe059a9844f216  embeddinggemma-2-BF16.gguf
2188ac1deca4b77dffefd603c2776a9d76d9d74ec01841392982ebb840b09135  embeddinggemma-2-Q8_0.gguf
cc8d7eb30a9984c5128d6b1ccdec7510bfce213dc92a840be0d20e2a62b26bcd  mmproj-embeddinggemma-2-BF16.gguf
0531309472a6bc6f4b146c3736eee7795ec9db1903c25490d3c937490cef6dd8  mmproj-embeddinggemma-2-Q8_0.gguf

Google's original:
197a32965d4b1105faf060417baa899e193fb73cd401f42ec9295234d5553d79  model.safetensors
```

## What this does not show

- That the model is safe or accurate, or how Google trained it.
- Who made the published files.
- That the same result would happen on another type of processor.

## Evidence

[`runs/run1/`](https://github.com/VeriSame/verisame.github.io/tree/main/results/2027-01-01-embeddinggemma-2/runs/run1) holds the comparison, the rebuild log and, in `used/`, the exact script, checker,
settings and build details for the compressed text part. [`runs/original-run1/`](https://github.com/VeriSame/verisame.github.io/tree/main/results/2027-01-01-embeddinggemma-2/runs/original-run1) and [`runs/original-run2/`](https://github.com/VeriSame/verisame.github.io/tree/main/results/2027-01-01-embeddinggemma-2/runs/original-run2) hold the same for the three files made from Google's original. Model files are not included. Local folder paths were replaced with `<project>`.

To repeat it, download the same revision and run `verify-gguf.sh setup ggml-org-embeddinggemma-2`, then
`verify-gguf.sh rebuild ggml-org-embeddinggemma-2 NEW_NAME plain`. Then run
`verify-lineage.sh setup embeddinggemma-2-original` and `verify-lineage.sh convert embeddinggemma-2-original NEW_NAME`.

## Licences

The model files are Apache 2.0, stated on [ggml-org's page](https://huggingface.co/ggml-org/embeddinggemma-2-GGUF/blob/6ea3e3a309d12a4779cfda98b8c19800d2d5da71/README.md) at the revision above.

VeriSame's scripts are licensed under the [Apache License 2.0](LICENSE.txt). This text and the results are licensed under
[Creative Commons Attribution 4.0 (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/). © 2027 Daniel Andrei R. Garcia.
