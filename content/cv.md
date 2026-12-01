+++
title = "CV"
description = "Curriculum vitae of Sam Larcombe Tee: Cambridge physics graduate working on AI pipelines for medical imaging."
template = "page.html"
+++

## Profile

Physics graduate (Cambridge MSci, First Class) with research experience building
and validating AI pipelines for clinical and 7T brain-tumour MRI. I want to
combine my physics background, the rapidly growing capabilities of AI, and
medical data to build imaging tools that have a direct impact on patients, and I
test such pipelines against known ground truth rather than trusting review alone.

## Education

**University of Cambridge** — *Oct 2022 – Jul 2026*\
*MSci and BA in Natural Sciences (Physics), integrated four-year Master's*

- **MSci: First Class Honours** (73%, 2026) · **BA: First Class Honours** (72%, 2025)
- Relevant marks: Master's project 78%, Medical Physics 77%, Advanced Quantum
  Physics 79%, Research Review 77%

## Research Experience

**Master's Project:** *[Part-to-Whole Registration of Pre- and Post-Mortem MRI](https://git.samtee.party/sam-tee/reg-project)* — *2025 – 2026*\
Supervised by Dr Ines P. Machado (Dept of Oncology) and Arif Jabbar (CRUK
Cambridge Institute). Awarded 78%.

- Located ~10 mm 7T post-mortem MRI slabs of glioblastoma brains within each
  patient's multi-sequence clinical MRI (T1, T1c, T2, FLAIR): the first step
  towards MRI–histology alignment.
- Built an end-to-end, config-driven Python pipeline: DICOM conversion, N4 bias
  correction, co-registration, skull stripping, segmentation, registration,
  metrics and visual QC.
- Chained and compared tools: SynthSeg and a pretrained BraTS SwinUNETR
  (MONAI/PyTorch, GPU), a GMM-MRF model (ANTs Atropos), and prompt-based MedSAM2
  foundation-model segmentation.
- Posed registration as optimisation: mutual-information rigid/affine
  registration (ANTs) and my own soft generalised-Dice optimiser on multi-class
  label maps (SciPy), over a sliding-window search.
- Explained why each method failed: fixation alters tissue relaxation and
  contrast, in-vivo models do not transfer to partial ex-vivo tissue (domain
  shift), and without spatial priors the cost landscape is nearly flat.
  Recommended acquisition changes and learning-based registration on synthetic
  slabs.
- Validated my registration optimiser on a synthetic phantom with a known motion.
- Communicated results in a thesis and a conference-style poster.

**Computing Project:** *[Multi-Spin Encoding for Ising Models](https://git.samtee.party/sam-tee/multi-spin-encoding)* — *2025*

- Monte Carlo simulation (Metropolis–Hastings and Wolff, up to 7D) storing 16
  spins per 64-bit integer with bitwise updates: 16× less memory. Validated
  against Onsager's exact 2D solution and benchmarked.

**Research Review:** *[Laminar-to-Turbulent Flow Transition](https://git.samtee.party/sam-tee/fluid-transition-review)* — *2025*\
Supervised by Dr Hrvoje Jasak. Awarded 77%.

- Reviewed transition physics and compared two RANS transition models against
  validation cases.

## Software Engineering

- Modular, documented imaging package with validated TOML configuration
  (pydantic) and public READMEs.
- Git throughout; pinned, reproducible environments with uv and Nix flakes
  (code, thesis and figures rebuild with one command).
- [dendrix](https://git.samtee.party/sam-tee/dendrix): one Nix flake defining 8 machines and 25+
  self-hosted services, with my own Git server and nightly CI pushing builds to
  a binary cache.

## Technical Skills

- **Programming and ML:** Python (NumPy, SciPy, scikit-learn, matplotlib), PyTorch, MONAI
- **Medical imaging:** ANTsPy, SimpleITK, nibabel, DICOM/NIfTI; multi-sequence
  brain MRI; segmentation, registration, image-similarity and overlap metrics
- **Numerical methods:** optimisation, Monte Carlo simulation, validation against
  known ground truth
- **Systems:** Linux and shell scripting, Git, Nix, uv, CI; LaTeX
- **Agentic AI tools:** coding agents (e.g. Claude Code, Codex) in a
  pair-programming style; built the Master's pipeline this way, with all output
  reviewed, tested and edited by me, and the use disclosed in the repository

## Teaching and Outreach

**Tutor** — *Freelance, 2022 – present*

- A-level physics, chemistry and mathematics; explaining technical ideas to
  non-specialists.

**STEM SMART Mentor** — *Nov 2023 – Apr 2024*

- Mentored a group of students applying to university; prepared and delivered
  slide sessions.

## References

Available on request.

## Contact

- Email: [sl2110@cantab.ac.uk](mailto:sl2110@cantab.ac.uk)
- Code: [git.samtee.party/sam-tee](https://git.samtee.party/sam-tee)
