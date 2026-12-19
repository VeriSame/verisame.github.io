---
title: VeriSame
---
<h1><img src="assets/verisame-logo.png" alt="VeriSame: AI supply chain security" width="420"></h1>

[About](about/)

Independent checks that the AI model file you download can be rebuilt from its published inputs, and traced back to the original model.

## Files checked

Each row is one downloadable file. Each check is answered for that file only.

So far: four files, all from one publisher. On 17 December 2026, only 5 of the 200 most-downloaded GGUF repositories on Hugging Face published the three inputs a rebuild needs (the full-precision file, the calibration file and the llama.cpp version), and all 5 came from that publisher.

| File (publisher / model / type) | Rebuilt from the publisher's inputs | Full-precision file traced to the original model | What the publisher discloses |
| --- | --- | --- | --- |
| [bartowski / Qwen3.5-0.8B / Q8_0](https://huggingface.co/bartowski/Qwen_Qwen3.5-0.8B-GGUF/blob/f36b1ea49a332ede8fe5f389bbf5b3575ef71f48/Qwen_Qwen3.5-0.8B-Q8_0.gguf) | **Matched** byte for byte, 17 Dec 2026. Per-tensor types and folder path read from the published file ([details](results/2026-12-17-qwen-lfm/)) | **Rounding only:** all tensors identical except 9 calculated ones, 18 Dec 2026 ([details](results/2026-12-18-qwen-original/)) | llama.cpp version, full-precision and calibration files: yes. Per-tensor types and folder path: no |
| [bartowski / Qwen3.5-0.8B / Q4_K_M](https://huggingface.co/bartowski/Qwen_Qwen3.5-0.8B-GGUF/blob/f36b1ea49a332ede8fe5f389bbf5b3575ef71f48/Qwen_Qwen3.5-0.8B-Q4_K_M.gguf) | **Matched** byte for byte, 17 Dec 2026. Per-tensor types and folder path read from the published file ([details](results/2026-12-17-qwen-lfm/)) | **Rounding only:** all tensors identical except 9 calculated ones, 18 Dec 2026 ([details](results/2026-12-18-qwen-original/)) | llama.cpp version, full-precision and calibration files: yes. Per-tensor types and folder path: no |
| [bartowski / LFM2.5-1.2B-Instruct / Q8_0](https://huggingface.co/bartowski/LiquidAI_LFM2.5-1.2B-Instruct-GGUF/blob/f340a9ed70277b23c0644107e7f7145ddf4d16ef/LiquidAI_LFM2.5-1.2B-Instruct-Q8_0.gguf) | **Matched** byte for byte, 17 Dec 2026. Folder path read from the published file ([details](results/2026-12-17-qwen-lfm/)) | **Matched** byte for byte, 18 Dec 2026 ([details](results/2026-12-18-lfm-original/)) | llama.cpp version, full-precision and calibration files: yes. Folder path: no. Per-tensor types: not needed for this file |
| [bartowski / LFM2.5-1.2B-Instruct / Q4_K_M](https://huggingface.co/bartowski/LiquidAI_LFM2.5-1.2B-Instruct-GGUF/blob/f340a9ed70277b23c0644107e7f7145ddf4d16ef/LiquidAI_LFM2.5-1.2B-Instruct-Q4_K_M.gguf) | **Matched** byte for byte, 17 Dec 2026. Folder path read from the published file ([details](results/2026-12-17-qwen-lfm/)) | **Matched** byte for byte, 18 Dec 2026 ([details](results/2026-12-18-lfm-original/)) | llama.cpp version, full-precision and calibration files: yes. Folder path: no. Per-tensor types: not needed for this file |

"Not checked" means no check was made. It is not a pass. These checks do not show that a model is safe; for malware, see Hugging Face's own scan on each file's page.

## Write-ups

- [Two GGUF models rebuilt: Qwen3.5-0.8B and LFM2.5-1.2B-Instruct](results/2026-12-17-qwen-lfm/) (17 December 2026). All four files matched byte for byte.
- [Back to the original model: Qwen3.5-0.8B](results/2026-12-18-qwen-original/) (18 December 2026). All tensors identical except 9 calculated ones, which differ only by rounding.
- [Back to the original model: LFM2.5-1.2B-Instruct](results/2026-12-18-lfm-original/) (18 December 2026, published 19 December). The whole file matched byte for byte.

Every result is published with its scripts, logs and hashes, so anyone can repeat the check.
