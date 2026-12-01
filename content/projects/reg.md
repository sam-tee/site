+++
title = "Finding a slab inside a whole brain"
description = "Master's project · Medical imaging."
weight = 1
template = "prose.html"
+++

*Master's project · Medical imaging · 2025–26. Awarded 78%.*

**Part-to-whole registration of pre- and post-mortem MRI.** Supervised by
Dr Ines P. Machado (Department of Oncology, University of Cambridge) and
Arif Jabbar (Cancer Research UK Cambridge Institute).

Glioblastoma is the most common malignant primary brain tumour in the UK. Much
of its resistance to treatment comes from variation at the cellular scale, which
histology can see but clinical MRI cannot. Aligning the two would let MRI-based
models of the tumour be checked against real tissue.

This project tackled the first step: locating **~10 mm thick 7T post-mortem
MRI slabs** of glioblastoma brains within each patient's **multi-sequence
clinical MRI** (T1, T1c, T2 and FLAIR, mostly 5–6 mm slices). It is hard because
a slab covers only a small part of the brain, its position and orientation were
not recorded, fixation shrinks and distorts the tissue, and fixed tissue images
very differently from living tissue.

<figure>
<img src="/img/reg-segmentation.png" alt="Sagittal, coronal and axial views of a pre-mortem brain reduced to grey matter, white matter and tumour-core labels" width="3501" height="1191" loading="lazy">
<figcaption>Pre-mortem brain reduced to grey matter, white matter and tumour-core labels (SynthSeg and SwinUNETR).</figcaption>
</figure>

## What I built

- An end-to-end, config-driven Python pipeline: DICOM conversion, N4 bias
  correction, co-registration, skull stripping, segmentation, registration,
  metrics and visual QC.
- Segmentation by chaining and comparing tools: SynthSeg and a pretrained BraTS
  SwinUNETR (MONAI/PyTorch, GPU) for the clinical scans, a GMM-MRF model
  (ANTs Atropos) for the slabs, and prompt-based MedSAM2 foundation-model
  segmentation.
- Registration posed as optimisation: mutual-information rigid and affine
  registration (ANTs) and my own soft generalised-Dice optimiser on multi-class
  label maps (SciPy), over a sliding-window search of candidate slab positions.
- A synthetic phantom with a known motion, to validate my optimiser.

## What I found

None of the approaches gave a robust automated registration, and explaining
*why* is the main contribution of the thesis. Fixation changes tissue relaxation
and contrast; models trained on living brains do not transfer to partial
ex-vivo tissue; and without spatial priors the cost landscape is nearly flat,
so high-scoring alignments can be anatomically wrong. I recommended changes to
how the slabs are acquired, and learning-based registration trained on
synthetic slabs.

The code was written in a pair-programming style with coding agents (Claude
Code, Codex), with every change reviewed and tested by me; this is disclosed in
the repository.

<p class="projlink"><a href="https://git.samtee.party/sam-tee/reg-project">Code ↗</a> · <a href="https://git.samtee.party/sam-tee/reg-project/src/branch/main/report/main.pdf">Thesis (PDF) ↗</a> · <a href="https://git.samtee.party/sam-tee/reg-project/src/branch/main/poster/poster.pdf">Poster (PDF) ↗</a></p>
