# Back to the original model: Qwen3.5-0.8B

By Daniel Andrei R. Garcia, working with AI coding agents.\
Converted: 18 December 2026. Published: 18 December 2026.

**In short:** bartowski's full-precision Qwen3.5-0.8B file is a direct conversion of Qwen's published model, apart from 11 numbers in 9 calculated tensors that differ by one rounding step. So for Qwen, the chain now runs from the compressed files back to Qwen's original model.

## Words used on this page

- **Original model:** the files Qwen published on Hugging Face, in the safetensors format.
- **Full-precision file (bf16):** the GGUF copy of the original model that a publisher then compresses into smaller files.
- **Tensor:** one block of the model's numbers. This file holds 335 of them.
- **Metadata:** labels stored in the file next to the tensors, such as the model's name and settings.
- **Layout:** where each part sits inside the file, and the padding between parts.
- **`ssm_a`:** one small tensor in each of the model's 18 linear-attention layers, 16 numbers each, that the converter calculates instead of reading directly.
- **Rounding step (ULP):** the smallest possible difference between two numbers stored in this format, a change in the last bit.

## Why this check

On 17 December I rebuilt bartowski's compressed Qwen3.5-0.8B files from bartowski's own full-precision file, and they matched byte for byte ([results](https://verisame.com/results/2026-12-17-qwen-lfm/)). That check started from bartowski's full-precision file. This one asks the earlier question: **was that full-precision file made from Qwen's original model?**

## Result (converted 18 December 2026)

I converted Qwen's original model with llama.cpp's own converter and compared the result with bartowski's full-precision file.

| What | Result |
| --- | --- |
| Tensors | **326 of 335 identical**, bit for bit |
| Metadata | 42 of 42 identical |
| Layout | identical |
| Whole file | different (9 tensors) |
| Our two conversions | identical bytes |
| **Verdict** | **Not a byte-for-byte match**, because of rounding only (below) |

**This is a rounding difference, not a sign of a substituted file.** All tensors are identical except 9 that the converter computes with `exp`, and only 11 numbers in those 9 differ, each by one rounding step.

**The 9 tensors that differ** are `ssm_a` tensors. The file has 18 of them, one per linear-attention layer: 9 are identical and 9 differ. The converter does not copy these: it calculates them from the original model as `-exp(A_log)`, 16 numbers per layer. The other 317 tensors are identical too, including those the converter reorders or adjusts, such as norm weights it adds 1 to.

## Watch it run

A terminal recording, with long pauses shortened to 2 seconds.

[Setup, both conversions and the check that they are the same](recordings/2026-12-18-run003-lineage.cast)

## Why the 11 numbers differ

The same original number always gives the same slightly different result, and nothing else in the file is affected. That points to how the value is computed on this machine. I tested this in `runs/003-qwen3.5-0.8b-original/exp-check/`:

| Calculation of `-exp(A_log)` | Matches bartowski's file | Matches ours |
| --- | --- | --- |
| PyTorch 2.6.0, the version llama.cpp lists for this converter, run with and without AVX2 (both gave the same values) | 9 of 18 layers | 18 of 18 |
| PyTorch 2.5.1, 2.7.1, 2.8.0, 2.9.1, 2.10.0, 2.11.0, 2.12.1, 2.14.1 and 2.16.0 | 9 of 18 layers | 18 of 18 |
| Higher precision (float64), then rounded | 15 of 18 layers | 8 of 18 |

Every PyTorch version gave our values on my computer. So the version is not the cause. The float64 row also shows that bartowski's values are not simply less precise than ours: even correctly rounded maths matches their file in only 15 of 18 layers. The most likely cause is the processor: my Intel Core i7-7700 has AVX2 but not AVX-512, and PyTorch uses different `exp` code on processors that have it. I have not tested that. **A run on an AVX-512 machine, or bartowski saying which processor they converted on, would settle it.**

## What this does not prove

- It does not prove the whole full-precision file came from the original model. 9 tensors differ, even if only by rounding.
- It does not show which processor or software bartowski used. The cause above is the most likely one, not a confirmed one.
- It covers one model, Qwen3.5-0.8B. LFM2.5-1.2B-Instruct was checked the same way on 18 December and matched byte for byte ([details](../2026-12-18-lfm-original/)).
- I tried one converter version and one revision of Qwen's model. I did not test other llama.cpp commits or other revisions, even though 326 identical tensors suggest the same conversion.
- That nobody changed the files on Hugging Face, or that the model is safe.

## What I chose

The publisher does not say how the full-precision file was made. These choices were mine:

- **Converter version:** llama.cpp `b9222`, commit `9a532ae4bab1b164052ce60a738f78538b421c66`. The model card names it for the compressed files; it may not be the version used for the conversion.
- **Original model revision:** `2fc06364715b967f1860aea9cf38778875588b17`, the latest on 18 December. It dates from 2 March 2026, before bartowski's upload on 19 May 2026, so it is the revision that was current then.
- **Folder name:** the converter read the original from `/models/Qwen3.5-0.8B`, the repository's own name.
- **Python packages:** those llama.cpp lists for this converter at that commit. The installed versions are in `runs/*/image/environment.txt`.

## How to repeat it

```bash
./verify-lineage.sh setup   qwen3.5-0.8b-original
./verify-lineage.sh convert qwen3.5-0.8b-original run1
./verify-lineage.sh convert qwen3.5-0.8b-original run2
./verify-lineage.sh same    qwen3.5-0.8b-original run1 run2
```

The script expects the project layout: `verify-lineage.sh` and `Containerfile.convert` at the top, the settings file in `models/`, `ggufcheck.py` in `tools/`, and bartowski's full-precision file from the earlier run in `runs/001-qwen3.5-0.8b/inputs/`.

- **Base image:** `ubuntu@sha256:b7521181b30c566b297c6b60a0a59124213353c05552c67c76285ffef2866486`, Python 3.12.3
- **Packages:** torch 2.6.0+cpu, numpy 1.26.4, safetensors 0.8.0, transformers 5.5.1
- **Processor:** Intel Core i7-7700 (AVX2, no AVX-512)
- **Conversion:** no network, original model mounted read-only. Command: `convert_hf_to_gguf.py /models/Qwen3.5-0.8B --outtype bf16`
- **Inputs:** the setup step checks the model weights and tokenizer against the hashes Hugging Face publishes, records the hashes of the other files, and checks them all again before each conversion.

To repeat the rounding test: `exp-check/exp_probe.py` calculates the values inside the container, `exp-check/loop.sh` repeats it for the other PyTorch versions (this step downloads packages, so it needs the network), and `exp-check/compare_exp.py` prints the tables above into `compare_exp.txt`.

### File hashes (SHA-256)

```text
Qwen's original model, revision 2fc06364715b967f1860aea9cf38778875588b17
04b1c301231dd422b8860db31311ab2721511346a32cb1e079c4c4e5f1fe4696  model.safetensors-00001-of-00001.safetensors
5f9e4d4901a92b997e463c1f46055088b6cca5ca61a6522d1b9f64c4bb81cb42  tokenizer.json

bartowski's full-precision file (bartowski/Qwen_Qwen3.5-0.8B-GGUF, revision f36b1ea49a332ede8fe5f389bbf5b3575ef71f48)
ad1549eedc613064971dcbbbfab6c9b7990984d1c9ab38f792c6f2ec1207bbc2  Qwen_Qwen3.5-0.8B-bf16.gguf

Our conversion, both runs
0725dd436546a8e3cefd6b1841e13262c5ee32c98ec30747e98e508fca6a5565  Qwen_Qwen3.5-0.8B-bf16.gguf
```

The hashes of all 12 original files are in `runs/003-qwen3.5-0.8b-original/SHA256SUMS.original`.

## Files in this folder

- `method/`: the conversion script (`verify-lineage.sh`), the container definition (`Containerfile.convert`), the settings file and the byte checker (`ggufcheck.py`).
- `runs/003-qwen3.5-0.8b-original/`: hashes, the container's build log and environment, and for each run the conversion log and the comparison. `exp-check/` holds the rounding test and its results. Model files are not included; their hashes are listed above.
- `recordings/`: a terminal recording (asciinema) of setup, both conversions and the `same` check. Play it with `asciinema play <file>`. The rounding test was not recorded; its outputs are in `exp-check/`.

My local folder paths in the logs and the recording were replaced with `<project>`. Nothing else was changed.

## Licence

The scripts are licensed under the [Apache License 2.0](LICENSE.txt). This text and the results are licensed under [Creative Commons Attribution 4.0 (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/). © 2026 Daniel Andrei R. Garcia.
