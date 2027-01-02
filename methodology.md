---
title: Methodology
description: How VeriSame rebuilds AI model files, compares them and decides the result
---
# Methodology

Many people who run AI models on their own computers download a converted or compressed copy, often made by someone other than the model's creator. VeriSame asks one question about that copy: **does it come out the same when we make it again from what its publisher says it was made from?**

This page explains how we check, what each result means and what it cannot tell you.

## Why it matters: an example

This is an invented scenario, not a real incident.

A hospital wants an AI model to summarise patient notes on its own computers. The staff choose a well-known model and download a popular compressed copy, made by a volunteer.

Unknown to them, an attacker has taken over the volunteer's account and replaced the file. The new copy works normally in almost every test, but its numbers were changed so that it leaves out drug allergies from some summaries.

![Diagram: an attacker replaces the compressed file on the download page, and the hospital downloads it. A malware scan, the page’s hash and a quick trial flag nothing.](assets/methodology-attack.svg)

The usual checks can miss this:

- **A malware scan** looks for harmful code. This file has none, only changed numbers.
- **The hash on the download page** matches, because the page now shows the attacker's file.
- **A quick trial** looks fine, because the change rarely shows.

**A rebuild can catch it.** Made again from the original model, the file comes out different, and the comparison lists which tensors changed. That does not prove an attack, but it tells the hospital not to use the file until someone explains the difference.

![Chart with invented data: the downloaded file and the rebuild mirror each other, except for 4 of 40 blocks, which are marked as different.](assets/methodology-rebuild.svg)

**A rebuild has limits here too.** If the original model was already harmful, or was designed to misbehave only once compressed, the copy would still match. Rebuilding shows where a file came from. It works alongside malware scans and safety tests, and does not replace them.

## Words used on this page

- **Original model:** the files released by the model's creator.
- **Full-precision file:** the original model converted to another format, before compression.
- **Compressed file:** a smaller version that stores the model's numbers with less detail.
- **GGUF:** a common file format for running models on your own computer.
- **Tensor:** one block of the model's numbers. A file holds hundreds of them.
- **Metadata:** labels stored beside the tensors, such as the model's name and settings.
- **SHA-256 hash:** a fingerprint of a file. If one byte changes, the fingerprint changes.

## Two questions

A published file is often made in two steps, so we check them separately.

| Step | Question |
| --- | --- |
| Full-precision file → compressed file | Does the compressed file follow from its stated inputs? |
| Original model → full-precision file | Does the full-precision file come from the original model? |

Some files are made in a single step. Each result says which steps were checked. **"Not checked" is not a pass.**

## How we choose files

A rebuild needs public inputs. We look for files whose publisher shares what the file was made from and how. Our results therefore lean towards publishers with good records, and do not show how common matching files are among AI models in general.

## How we check a file

1. **Fix the inputs.** We write down the exact revision of every repository, the tool version and the SHA-256 hash of the model files. A download with the wrong hash stops the check.
2. **Build the tools.** We build or install them in a container, a closed-off environment, with a fixed base image and fixed package versions. Our first checks, on 17 and 18 December 2026, fixed the base image but not every package version.
3. **Rebuild the file.** This runs with no network access, and the rebuild cannot see the published file it will be compared with.
4. **Compare.** We compare the whole file, then every tensor, all the metadata and the layout. We list every difference.
5. **Test the checker.** We change one bit in a copy of our rebuilt compressed file. The checker must notice.
6. **Publish the evidence.** Each result comes with its settings, scripts, logs and hashes.

We rebuild some files more than once, to show that our own process gives the same bytes each time. The result page says when we did.

## When a detail is missing

Publishers do not always list everything. When something is missing, we may:

- **choose it ourselves**, such as a package version from around the upload date; or
- **read it from the published file**, such as the compression type of each tensor.

The second is weaker evidence, because the setting comes from the file being checked. It can show that the model's numbers follow from the inputs with that setting, but not that the setting was the right one. Each result lists what the publisher did not disclose.

## What the results mean

![Five small pictures with invented data, one for each result: matched, not a full match, different, rounding only and not checked. The table below explains each one.](assets/methodology-results.svg)

| Result | Meaning |
| --- | --- |
| **Matched** | Every byte of the two files is the same |
| **Not a full match** | Every tensor is the same, but the metadata or layout differs |
| **Different** | At least one tensor differs |
| **Rounding only** | Used when tracing to the original model: the only differences are tiny ones in calculated numbers. This is not a byte-for-byte match |
| **Not checked** | We made no check |

If a check stops with an error, it gives no result.

## When a file does not match

A difference is not proof of tampering. A different tool version, a missing setting or another type of processor can also cause one.

We look for the cause and contact the publisher, privately or in a public issue, before we publish a result page for a mismatch. We then list what differs and mark the result **Awaiting review** until someone outside VeriSame has reviewed it.

## What a match does not show

- That the model is safe, accurate or free of hidden behaviour.
- How the original model was trained, or on what data.
- Who uploaded the file.
- That other files from the same publisher also match.
- That another type of processor would give the same bytes. We have used one computer so far, with an Intel Core i7-7700.
- That a file uploaded later under the same name is the same. Compare its SHA-256 hash with the one on our page.

## Check it yourself

You do not have to trust us. To see whether your download is the file we checked, run this on Linux and compare the output with the hash on the result page:

```bash
sha256sum FILE.gguf
```

To repeat a rebuild, use the steps on its result page and the scripts in [verisame-tools](https://github.com/VeriSame/verisame-tools). You need Linux, Podman, Python 3 and curl.

If you get a different result, please [open an issue](https://github.com/VeriSame/verisame-tools/issues) with your logs.

## Who does the work

Daniel Andrei R. Garcia runs VeriSame and works with AI coding agents. The agents help write the scripts and pages. The result itself comes from comparing the files, not from an AI's opinion.

We are not the first to rebuild model files. Liu and Tsai studied popular GGUF repositories in October 2026 ([arXiv:2610.19498](https://arxiv.org/abs/2610.19498)), and our first Qwen result repeated part of their work.
