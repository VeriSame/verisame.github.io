# Two GGUF models rebuilt: Qwen3.5-0.8B and LFM2.5-1.2B-Instruct

By Daniel Andrei R. Garcia, working with AI coding agents.\
Rebuilt: 17 December 2026. Published: 18 December 2026.

## Words used on this page

- **GGUF:** a file format for AI models that people run on their own computers.
- **Tensor:** one block of the model's numbers. A model file holds hundreds of them.
- **Metadata:** labels stored in the file next to the tensors, such as the model's name and settings.
- **imatrix:** a calibration file the publisher uses to decide which numbers matter most when compressing.
- **Q8_0 and Q4_K_M:** two compression levels. Q8_0 keeps more detail; Q4_K_M is smaller.

**What this means:** if you rebuild a file from the same inputs with the same tools, you get the same bytes. Then anyone can check a download without trusting the person who made it, or me, as long as they read the script.

## Result (rebuilt 17 December 2026)

I rebuilt four compressed model files from the inputs their publisher, bartowski, put online. **All four matched the published files byte for byte.**

| Model | File | Tensors | Metadata | Whole file | Verdict |
| --- | --- | --- | --- | --- | --- |
| Qwen3.5-0.8B | Q8_0 | 335/335 | 46/46 | identical | **Reproducible** |
| Qwen3.5-0.8B | Q4_K_M | 335/335 | 46/46 | identical | **Reproducible** |
| LFM2.5-1.2B-Instruct | Q8_0 | 148/148 | 43/43 | identical | **Reproducible** |
| LFM2.5-1.2B-Instruct | Q4_K_M | 148/148 | 43/43 | identical | **Reproducible** |

**Limits of this result:** the compression type of each Qwen tensor, and each model's folder path (one path per model, recorded in both of its files), were read from the published files, because the model cards do not list them. Details are below. For Qwen, the match shows that the model data follows from the inputs with those types. It does not show that the types were the right choice.

I rebuilt each Qwen file three times and each LFM file twice, and got the same bytes every time. I compared every byte and set no differences aside.

## Watch it run

Terminal recordings, with long pauses shortened to 2 seconds.

[LFM2.5-1.2B-Instruct, run 1: download, build and rebuild](recordings/2026-12-17-lfm-plain1.cast)

[LFM2.5-1.2B-Instruct: one-bit test, then run 2 and the check that both runs are the same](recordings/2026-12-17-lfm-plain2.cast)

[Qwen3.5-0.8B, run 3: rebuild with the recipe](recordings/2026-12-17-qwen-run3.cast)

## What is recorded and what is in the logs

Every run wrote its own logs, which are in `runs/`. Three runs were also recorded as terminal sessions, in `recordings/`. The recordings show the output of each step, not the commands typed.

| Evidence | Qwen | LFM |
| --- | --- | --- |
| Rebuilds that matched | Runs 1, 2 and 3: logs. Run 3: also recorded | Runs 1 and 2: logs and recordings |
| Second rebuild gave the same bytes | See the row above: all three runs matched | Logs and recording |
| One-bit change was noticed | Logs only (run 1) | Logs and recording |
| Rebuild without the recipe did not match | Logs only | Does not apply |

Qwen runs 1 and 2 were my first runs, made before I started recording. I then repeated the rebuild on camera as run 3, so the one-bit test for Qwen exists only in the logs.

## What is repeated and what is new

**Qwen: I repeat.** Liu and Tsai reported the same tensor matches in October 2026 ([arXiv:2610.19498](https://arxiv.org/abs/2610.19498)). Red Hat Research's aibom-security project later repeated the Q4_K_M file ([their notes](https://github.com/RedHatResearch/aibom-security/blob/cc1a1120fd56f7490d2f3fe5b908e8239e105da5/smokes/what-you-sign/README.md), [the comment from 20 October](https://github.com/RedHatResearch/aibom-security/issues/26#issuecomment-6289519448)). Their rebuilt file still differed in one metadata entry, a recorded folder path. Before my rebuild, I gave the input files the same folder path as the publisher's, so the tool recorded the same path itself and the whole file matches too. Nothing was edited after the rebuild.

**LFM: I add.** I found no earlier public rebuild of these two files. On 17 December 2026 I searched the Hugging Face discussions for this model, GitHub (including the exact file hashes), the paper's data, ggufpacker and ggufkit. I cannot rule out one that I missed.

## What I had to read from the published files

This matters, because a setting taken from the file being checked is weaker evidence than one the publisher documented.

| | Qwen | LFM |
| --- | --- | --- |
| Compression type of each tensor (the "recipe") | Read from the published file. The model card does not list it | **Not needed.** The standard settings were enough |
| Folder path of the calibration file | Read from the published file | Read from the published file |

The folder path changes one line of metadata. It does not change the model data. So for LFM, **the model data needed no settings from the published files**, only the published inputs, the llama.cpp version on the model card and the standard build described below. Only the whole-file match needed the path.

I have asked the publisher to confirm both details.

## What this does not prove

- That bartowski's full-precision files came from the original models. I checked both on 18 December. Qwen: every tensor is identical except 9 calculated ones, which differ only by rounding ([details](../2026-12-18-qwen-original/)). LFM: the whole file matched byte for byte ([details](../2026-12-18-lfm-original/)).
- That nobody changed the files on Hugging Face. Anyone with access to the repository could upload or replace a file, and this check cannot tell who did.
- That the models are safe, or how they were trained.
- That the same match would happen on another type of processor. I tested x86-64 only.

## Tests that had to fail

| Test | Qwen Q8_0 | Qwen Q4_K_M | LFM Q8_0 | LFM Q4_K_M |
| --- | --- | --- | --- | --- |
| One bit changed in a copy of the rebuilt file (for Qwen, in the logs only) | Noticed | Noticed | Noticed | Noticed |
| Rebuilt without the recipe, using standard settings for every tensor instead of the per-tensor compression types | No match, 299/335 | No match, 260/335 | Does not apply | Does not apply |

The 299 and 260 are the same counts as in the paper.

## How to repeat it

| | Qwen | LFM |
| --- | --- | --- |
| Repository | [bartowski/Qwen_Qwen3.5-0.8B-GGUF](https://huggingface.co/bartowski/Qwen_Qwen3.5-0.8B-GGUF) | [bartowski/LiquidAI_LFM2.5-1.2B-Instruct-GGUF](https://huggingface.co/bartowski/LiquidAI_LFM2.5-1.2B-Instruct-GGUF) |
| Revision | `f36b1ea49a332ede8fe5f389bbf5b3575ef71f48` | `f340a9ed70277b23c0644107e7f7145ddf4d16ef` |
| llama.cpp, from the model card | `b9222`, commit `9a532ae4bab1b164052ce60a738f78538b421c66` | `b7610`, commit `c6f0e832da05bd5342e39b0fb1026fcb3b6b8bf2` |
| Folder path | `/models_out/Qwen3.5-0.8B-GGUF` | `/models_out/LFM2.5-1.2B-Instruct-GGUF` |

Both used the same setup, which was my choice because the model cards do not give one:

- **Base image:** `ubuntu@sha256:b7521181b30c566b297c6b60a0a59124213353c05552c67c76285ffef2866486`
- **Compiler:** gcc 13.3.0, Release build. I checked the compiled compression code with `objdump` and found no fused multiply-add instructions, which can change how numbers are rounded. The count, 0, is in `runs/*/image/environment.txt`.
- **Processor:** Intel Core i7-7700
- **Rebuild:** no network, and the container could not see the published files.
- **Inputs:** the setup step checks every downloaded file against its SHA-256 hash, and before every rebuild the script checks the inputs again and stops if one has changed. So the input hashes below are the files actually used.

The LFM command:

```bash
llama-quantize --imatrix "$DIR/$NAME-imatrix.gguf" "$DIR/$NAME-bf16.gguf" "$OUT" Q8_0   # or Q4_K_M
```

Qwen's command is the same, plus one `--tensor-type` option for each of its 335 tensors. Each option sets the compression type of one tensor, for example:

```bash
--tensor-type '^token_embd\.weight$=q6_k'
```

This one, copied from line 2 of the Q4_K_M recipe, says: compress the tensor named `token_embd.weight` with type `q6_k`. The full lists are in `runs/001-qwen3.5-0.8b/recipes/`.

### File hashes (SHA-256)

Each rebuilt file has the same hash as the published one.

```text
Qwen, published and rebuilt
7182e2362766bb9569209bbc24cf1a4cdfbb8ab161babdb2080c84fa62c08c2f  Qwen_Qwen3.5-0.8B-Q8_0.gguf
fb044e93939a70469c905781334f5de1e6c8b608ced6cbc8c9249bd4127d9526  Qwen_Qwen3.5-0.8B-Q4_K_M.gguf

Qwen, inputs (bf16 is the full-precision file, imatrix the calibration file)
ad1549eedc613064971dcbbbfab6c9b7990984d1c9ab38f792c6f2ec1207bbc2  Qwen_Qwen3.5-0.8B-bf16.gguf
e79b46b28c107fcdc0e39711075099f64738c00721120b11f30fc9a3d65322df  Qwen_Qwen3.5-0.8B-imatrix.gguf

LFM, published and rebuilt
85d94fbe158d173444ad2b95c4c90845784ec04a0c918190aa029e3c4fc2e42f  LiquidAI_LFM2.5-1.2B-Instruct-Q8_0.gguf
baaf531531f397456e46b89554fd66f30ec84b57d5b0cfd6365785cd3db12a97  LiquidAI_LFM2.5-1.2B-Instruct-Q4_K_M.gguf

LFM, inputs
800ce028a8b3af993c1292ffbd781904cdc18d7a2514d75de807ca668dabb662  LiquidAI_LFM2.5-1.2B-Instruct-bf16.gguf
ecf6afd3f20515f1acb013ac2e5a0d53a6d5803a0479109fa0d756e2ed87f59c  LiquidAI_LFM2.5-1.2B-Instruct-imatrix.gguf
```

## Files in this folder

- `method/`: the rebuild script (`verify-gguf.sh`), the container definition (`Containerfile`), the byte checker (`ggufcheck.py`) and one settings file per model.
- `runs/001-qwen3.5-0.8b/` and `runs/002-lfm2.5-1.2b/`: hashes, recipes, rebuild logs, comparisons and tamper tests for each run. `used/` holds the exact copies of the scripts each run used. Model files are not included; their hashes are listed above, and the published files can be downloaded from the repositories.
- `recordings/`: terminal recordings (asciinema) of Qwen run 3 and both LFM runs. Play one with `asciinema play <file>`.
- `count/`: the script behind the count of checkable repositories on 17 December 2026.

My local folder paths in the logs and recordings were replaced with `<project>`. The publisher's own paths stored in the model files, such as `/models_out/...`, are left as they are. Nothing else was changed.

## Licence

The scripts are licensed under the [Apache License 2.0](LICENSE.txt). This text and the results are licensed under [Creative Commons Attribution 4.0 (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/). © 2026 Daniel Andrei R. Garcia.
