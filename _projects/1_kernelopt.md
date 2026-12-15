---
layout: page
title: KernelOPT
description: "Profiling-guided multi-agent system for GPU kernel optimization. Geomean speedups of 1.40× / 1.15× / 1.07× over torch.compile on KernelBench L1/L2/L3 (NVIDIA H200)."
importance: 1
category: research
github: https://github.com/TorchedHat/KernelOPT
---

**arXiv preprint** · [arXiv:2609.30059](https://arxiv.org/abs/2609.30059) · [HTML](https://arxiv.org/html/2609.30059v3)

[KernelOPT](https://github.com/TorchedHat/KernelOPT) is a profiling-guided multi-agent system for GPU kernel optimization. It inspects generated Triton kernels and external library calls in `torch.compile` / Inductor artifacts, then synthesizes and refines candidates with Nsight Compute feedback. Four verification gates combine execution checks, multi-seed numerical comparison, model-level checking and end-to-end performance gating.

- Supports **PyTorch** `nn.Module`s, standalone **Triton** kernels and **Helion** kernels
- Dispatch-aware: preserves fast cuBLAS / cuDNN calls instead of blindly replacing them with slower Triton
- Evaluated on all **250 KernelBench** problems on NVIDIA H200: geomean speedups over `torch.compile` of **1.40×** (L1), **1.15×** (L2) and **1.07×** (L3); among problems clearing the 1.03× gate, **2.54× / 1.84× / 1.37×**
- Corresponding author; equal contribution with Sanskar Prasad (Red Hat PyTorch internship)

[Code](https://github.com/TorchedHat/KernelOPT) · [arXiv](https://arxiv.org/abs/2609.30059) · [HTML](https://arxiv.org/html/2609.30059v3)
