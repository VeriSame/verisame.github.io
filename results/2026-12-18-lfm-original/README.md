# Back to the original model: LFM2.5-1.2B-Instruct

By Daniel Andrei R. Garcia, working with AI coding agents.\
Converted: 18 December 2026, and again on 19 December for the recording. Published: 19 December 2026.

**In short:** bartowski's full-precision LFM2.5-1.2B-Instruct file is byte for byte the same as a fresh conversion of Liquid AI's published model. With the rebuilds of 17 December, the chain for this model now runs, matching exactly at every step, from the compressed files back to Liquid AI's original model.

## Words used on this page

- **Original model:** the files Liquid AI published on Hugging Face, in the safetensors format.
- **Full-precision file (bf16):** the GGUF copy of the original model that a publisher then compresses into smaller files.
- **Tensor:** one block of the model's numbers. This file holds 148 of them.
- **Metadata:** labels stored in the file next to the tensors, such as the model's name and settings.
- **Layout:** where each part sits inside the file, and the padding between parts.

## Why this check

On 17 December I rebuilt bartowski's compressed LFM2.5-1.2B-Instruct files from bartowski's own full-precision file, and they matched byte for byte ([results](https://verisame.com/results/2026-12-17-qwen-lfm/)). That check started from bartowski's full-precision file. This one asks the earlier question: **was that full-precision file made from Liquid AI's original model?**

## Result (converted 18 December 2026)

I converted Liquid AI's original model with llama.cpp's own converter and compared the result with bartowski's full-precision file.

| What | Result |
| --- | --- |
| Tensors | **148 of 148 identical**, bit for bit |
| Metadata | 39 of 39 identical (the compressed files of 17 December have 43 entries; this full-precision file has 39) |
| Layout | identical |
| Whole file | **identical**, same SHA-256 |
| Our four conversions | identical bytes (two on 18 December, two on 19 December) |
| **Verdict** | **Matched byte for byte** |

For Qwen3.5-0.8B, the same check left 11 numbers that differed by one rounding step, in tensors the converter calculates with `exp` ([details](https://verisame.com/results/2026-12-18-qwen-original/)). I read the converter code at commit `c6f0e832da05bd5342e39b0fb1026fcb3b6b8bf2` (b7610). For this model it does no calculation that can round a value. Liquid AI's file stores all 148 tensors in bf16. The converter copies 93 of them unchanged and widens the other 55 from bf16 to f32, which is exact. Ten of those 55, the short-convolution weights (`blk.*.shortconv.conv.weight`), are also reshaped: a dimension of size 1 is dropped, which keeps the same numbers in the same order. That is the likely reason it matched exactly. This describes that commit only; other versions may convert this model differently.

## Watch it run

A terminal recording, with long pauses shortened to 2 seconds.

[Setup, both conversions and the check that they are the same](recordings/2026-12-19-run004-lfm-lineage.cast)

## What this does not prove

- That the original model on Liquid AI's repository is what Liquid AI trained. This check starts from their published files.
- That nobody changed the files on Hugging Face, or that the model is safe.
- That the same match would happen on another type of processor. I tested x86-64 only.
- That other versions or revisions give the same file. I tried one converter version and one revision of Liquid AI's model.

## What I chose

The publisher does not say how the full-precision file was made. These choices were mine:

- **Converter version:** llama.cpp `b7610`, commit `c6f0e832da05bd5342e39b0fb1026fcb3b6b8bf2`. The model card names it for the compressed files; the exact match suggests it was also used for the conversion, or one that converts this model the same way.
- **Original model revision:** `205939ab34ce3eaa85f527376fe3f425fcefa782`, uploaded on 6 January 2026 at 00:29 UTC. bartowski uploaded the full-precision file at 03:51 UTC the same day, and the next commit to Liquid AI's repository came on 7 January, so this is the revision that was current then.
- **Folder name:** the converter read the original from `/models/LFM2.5-1.2B-Instruct`, the repository's own name.
- **Python packages:** those llama.cpp lists for this converter at that commit. The installed versions are in `runs/*/image/environment.txt`.

## How to repeat it

```bash
./verify-lineage.sh setup   lfm2.5-1.2b-original
./verify-lineage.sh convert lfm2.5-1.2b-original run3
./verify-lineage.sh convert lfm2.5-1.2b-original run4
./verify-lineage.sh same    lfm2.5-1.2b-original run3 run4
```

The script expects the project layout: `verify-lineage.sh` and `Containerfile.convert` at the top, the settings file in `models/`, `ggufcheck.py` in `tools/`, and bartowski's full-precision file from the earlier run in `runs/002-lfm2.5-1.2b/inputs/`. It is the script from the [Qwen check](https://verisame.com/results/2026-12-18-qwen-original/), with one fix: its setup step said "Download Qwen's original model" for any model. It now names the model it downloads. I fixed that and recorded the whole check again on 19 December (run3 and run4); nothing else changed.

- **Base image:** `ubuntu@sha256:b7521181b30c566b297c6b60a0a59124213353c05552c67c76285ffef2866486`, Python 3.12.3
- **Packages:** torch 2.6.0+cpu, numpy 1.26.4, safetensors 0.8.0, transformers 4.57.6
- **Processor:** Intel Core i7-7700 (AVX2)
- **Conversion:** no network, original model mounted read-only. Command: `convert_hf_to_gguf.py /models/LFM2.5-1.2B-Instruct --outtype bf16`
- **Inputs:** the setup step checks the model weights against the hash Hugging Face publishes, records the hashes of the other files, and checks them all again before each conversion.

### File hashes (SHA-256)

```text
Liquid AI's original model, revision 205939ab34ce3eaa85f527376fe3f425fcefa782
1ba63d9adb03ae43581db0e136e4416febe0441aff7296397bd455fb6017f73a  model.safetensors

bartowski's full-precision file (bartowski/LiquidAI_LFM2.5-1.2B-Instruct-GGUF, revision f340a9ed70277b23c0644107e7f7145ddf4d16ef)
and our conversion, all four runs
800ce028a8b3af993c1292ffbd781904cdc18d7a2514d75de807ca668dabb662  LiquidAI_LFM2.5-1.2B-Instruct-bf16.gguf
```

The hashes of all 9 original files are in `runs/004-lfm2.5-1.2b-original/SHA256SUMS.original`.

## Files in this folder

- `method/`: the conversion script (`verify-lineage.sh`), the container definition (`Containerfile.convert`), the settings file and the byte checker (`ggufcheck.py`).
- `runs/004-lfm2.5-1.2b-original/`: hashes, the container's build logs and environment, and for each run the conversion log and the comparison. The image was built on 18 December (`build.log`); the 19 December setup reused it unchanged (`build-2026-12-19.log`). Model files are not included; their hashes are listed above.
- `recordings/`: a terminal recording (asciinema) of the 19 December setup, both conversions (run3 and run4) and the `same` check. Play it with `asciinema play <file>`.

My local folder paths in the logs and the recording were replaced with `<project>`. Nothing else was changed.

## Licence

The scripts are licensed under the [Apache License 2.0](LICENSE.txt). This text and the results are licensed under [Creative Commons Attribution 4.0 (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/). © 2026 Daniel Andrei R. Garcia.
