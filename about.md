---
title: About
---
# About

<img src="assets/daniel-garcia.jpg" alt="Daniel Andrei R. Garcia" width="240" align="right" style="margin: 0 0 1em 1.5em; border-radius: 8px;">

VeriSame is run by **Daniel Andrei R. Garcia**, a technical researcher and writer from the Philippines. It is my own project, separate from my work at WalletScrutiny.

## What I do

Since July 2021 I have worked at [WalletScrutiny.com](https://walletscrutiny.com), checking whether Bitcoin wallet apps can be rebuilt from their published source code into the same files that users download. This is called a reproducible build. I have written more than 800 verification reports, covering more than 80 Android, desktop and hardware wallets.

I do much of this work with AI coding agents. I decide what to check, direct the agents and check their findings against the evidence. For example:

- I designed a Windows build environment that runs inside Linux. It reproduced Sparrow Wallet's Windows release and replaced a cloud build service for that check.
- I direct an automated process for broken verification scripts. When a wallet's new release no longer builds, AI agents find the cause, fix the script and review each other's work, and a person approves each step.

## Why VeriSame

Open AI models now face the same supply-chain risk as wallet apps: people download a file and trust that it is what the publisher says. VeriSame applies the same check to open model files. It rebuilds a publisher's GGUF file from its published inputs, compares the result byte for byte, and traces it back to the original model. Every result is published with its scripts, logs and hashes, so anyone can repeat it.

## Background

- **Writing:** a freelance writer since 2010, with more than 3 million words published.
- **Education:** B.A. in Social Science (Philosophy and Political Science), University of the Philippines Baguio.
- **Security study:** Google Cybersecurity Professional Certificate (in progress, 6 of 8 courses completed); MITRE ATT&CK Fundamentals (Cybrary); AI and Application Security (LinkedIn Learning).

## Links

- GitHub: [xrviv](https://github.com/xrviv)
- Results: [verisame.com](https://verisame.com/)
