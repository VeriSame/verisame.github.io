# Verisame

Independent checks that the AI model file you download can be rebuilt from its published inputs.

## Results

- [Two GGUF models rebuilt: Qwen3.5-0.8B and LFM2.5-1.2B-Instruct](results/2026-12-17-qwen-lfm/) (17 December 2026). All four files matched byte for byte.
- [Back to the original model: Qwen3.5-0.8B](results/2026-12-18-qwen-original/) (18 December 2026). All tensors identical except 9 calculated ones, which differ only by rounding.

Every result is published with its scripts, logs and hashes, so anyone can repeat the check.
