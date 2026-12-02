# Resting-State Theta and Alpha Oscillations in Amputation and Phantom Limb Pain (HD-EEG)

[![Brain Topography 2026](https://img.shields.io/badge/Brain%20Topography%20%282026%29-10.1007%2Fs10548--026--01210--w-blue)](https://doi.org/10.1007/s10548-026-01210-w)
[![OSF Preregistration](https://img.shields.io/badge/OSF%20Preregistration-10.17605%2FOSF.IO%2FRW2MA-337ab7)](https://doi.org/10.17605/OSF.IO/RW2MA)
[![Zenodo Code](https://img.shields.io/badge/Zenodo%20Code-10.5281%2Fzenodo.17977342-informational)](https://doi.org/10.5281/zenodo.17977342)
[![OpenNeuro Dataset](https://img.shields.io/badge/OpenNeuro-ds006921-brightgreen)](https://doi.org/10.18112/openneuro.ds006921.v1.1.1)
[![License: CC BY 4.0](https://img.shields.io/badge/License-CC%20BY%204.0-lightgrey.svg)](LICENSE)

[![Prior Work: IEEE EMBC 2021](https://img.shields.io/badge/Prior%20Work%20%7C%20IEEE%20EMBC%20%282021%29-10.1109%2FEMBC46164.2021.9630561-purple)](https://doi.org/10.1109/EMBC46164.2021.9630561)
[![Prior Work: OHBM 2019](https://img.shields.io/badge/Prior%20Work%20%7C%20OHBM%20%282019%29-Abstract%20PDF-purple)](https://research.chalmers.se/publication/513871/file/513871_AdditionalFile_8bee792d.pdf)
[![Prior Work: ICPLP 2020](https://img.shields.io/badge/Prior%20Work%20%7C%20ICPLP%20%282020%29-Details-purple)](#related-prior-work-on-this-eeg-cohort)

## Project Hub

This repository gathers the open-science artifacts for our resting-state high-density EEG research program on phantom limb pain (PLP), centered on the pre-registered 2026 study by **Malin Ramne** (Chalmers University of Technology) and **[Eva Lendaro](https://evalendaro.github.io/)** (MIT) together with earlier foundational work on overlapping EEG cohorts:

| Resource | Description | Link / DOI |
| :--- | :--- | :--- |
| **Published Article (2026)** | *Brain Topography*, 39(4):58 — Open Access (CC-BY 4.0) | [10.1007/s10548-026-01210-w](https://doi.org/10.1007/s10548-026-01210-w) · [PMID 42171820](https://pubmed.ncbi.nlm.nih.gov/42171820/) · [PMC13197317](https://pmc.ncbi.nlm.nih.gov/articles/PMC13197317/) |
| **Preregistration** | OSF Secondary Data Preregistration & Statistical Analysis Plan | [osf.io/rw2ma](https://osf.io/rw2ma/) · [10.17605/OSF.IO/RW2MA](https://doi.org/10.17605/OSF.IO/RW2MA) |
| **Analytic Code** | MATLAB preprocessing & statistical analysis pipeline (mirrored here) | [10.5281/zenodo.17977342](https://doi.org/10.5281/zenodo.17977342) (v1: [zenodo.17977343](https://doi.org/10.5281/zenodo.17977343)) |
| **Open BIDS Dataset** | High-Density Resting-State EEG of PLP & Controls (`N = 38`, CC0) | [OpenNeuro ds006921](https://doi.org/10.18112/openneuro.ds006921.v1.1.1) · [GitHub Mirror](https://github.com/OpenNeuroDatasets/ds006921) · [NEMAR](https://nemar.org/dataset/on006921) |
| **Prior Paper (EMBC 2021)** | Common Spatial Pattern (CSP) + ML detection of PLP from resting EEG (`N = 26`, 93.7% LOOCV) | [10.1109/EMBC46164.2021.9630561](https://doi.org/10.1109/EMBC46164.2021.9630561) · [PMID 34891394](https://pubmed.ncbi.nlm.nih.gov/34891394/) · [Full-Text PDF](https://research.chalmers.se/publication/533207/file/533207_Fulltext.pdf) |
| **Prior Posters / Talks (2019–2020)** | Preliminary alpha-oscillation EEG analyses on early cohort subsets (OHBM 2019 & ICPLP 2020) | [OHBM 2019 Abstract PDF](https://research.chalmers.se/publication/513871/file/513871_AdditionalFile_8bee792d.pdf) · [Chalmers Record](https://research.chalmers.se/en/publication/513871) · [Details ↓](#related-prior-work-on-this-eeg-cohort) |

> **Archival Mirror Note:** All files in `code/` are extracted verbatim (MD5-verified) from the Zenodo archive [10.5281/zenodo.17977343](https://doi.org/10.5281/zenodo.17977343) (`code.zip`) under the original **CC-BY 4.0** license, crediting Malin Ramne & Eva Lendaro.

---

## Overview & Key Findings

Resting-state electroencephalography (EEG) studies of chronic and neuropathic pain frequently report elevated **theta-band (4–8 Hz) power** and slowing of **peak alpha frequency (PAF, 8–12.9 Hz)**, often linked to thalamocortical dysrhythmia. In this pre-registered cross-sectional study, we tested whether those oscillatory signatures generalize to phantom limb pain using high-density (64- or 128-channel) eyes-closed resting-state EEG across three groups (`N = 38` subjects total):

* **13** amputees with phantom limb pain (`AmpPLP`)
* **6** amputees without phantom limb pain (`AmpNoPLP`)
* **19** intact, pain-free controls (`IC`)

Analysis scripts were finalized under randomly permuted (blinded) group labels prior to unblinding. Statistical inference used linear mixed-effects models with subject-level bootstrap confidence intervals, multiple sensitivity analyses, and cluster-based permutation testing (CBPT).

**Summary of findings:**
* Across primary and sensitivity analyses, we found **no evidence for a robust association between PLP and either theta power or peak alpha frequency**.
* Some analyses showed **amputation-related differences in the alpha band**, pointing toward possible alpha-band alterations associated with limb loss rather than pain per se.
* Exploratory analyses indicated a positive association between one PAF metric and pain intensity, though results were sensitive to methodological choices (e.g., spectral maximum vs. center of gravity) and should be interpreted with caution.
* Together, the results indicate that resting-state EEG markers commonly reported in other chronic pain conditions do not straightforwardly generalize to PLP.

---

## Original Article

Ramne, M., & Lendaro, E. (2026). Resting-State Theta and Alpha Oscillations in Amputation and Phantom Limb Pain: A Pre-Registered High-Density EEG Study. *Brain Topography*, 39(4), 58.
* **DOI:** [10.1007/s10548-026-01210-w](https://doi.org/10.1007/s10548-026-01210-w)
* **PubMed:** [PMID 42171820](https://pubmed.ncbi.nlm.nih.gov/42171820/)
* **Open Access Full Text:** [PMC13197317](https://pmc.ncbi.nlm.nih.gov/articles/PMC13197317/)

---

## Repository Contents

```text
.
├── code/                                   # Mirror of Zenodo 10.5281/zenodo.17977343 (code.zip)
│   ├── preprocessing.m                     # BIDS import, DISCOVER-EEG preprocessing, and feature extraction
│   ├── main_analysis.m                     # Confirmatory analyses: theta power, theta CBPT, PAF (max & CoG)
│   ├── exploratory_analysis.m              # Exploratory analyses: alpha/broadband CBPT, topographies, pain intensity
│   ├── params.json                         # Pipeline parameters (paths, filtering, ICA, epoching, spectral settings)
│   ├── commonChannels.txt                  # Common 59-channel subset shared across 64- and 128-channel montages
│   ├── BaselineChanlocs.mat                # Reference channel locations for harmonization
│   ├── README.txt                          # Original Zenodo archive README
│   └── Supporting functions/               # Custom MATLAB analysis & diagnostic helpers
│       ├── BinPSD.m
│       ├── BootstrapCIs.m
│       ├── EstimateEffectSize.m
│       ├── GetAndRenameCommonChannels.m
│       ├── GetStats.m
│       ├── GetStudyFeatures.m
│       └── RunModelDiagnostics.m
├── CITATION.cff                            # Machine-readable citation metadata
└── LICENSE                                 # Creative Commons Attribution 4.0 International (CC-BY 4.0)
```

---

## Dataset & Prerequisites

### 1. Download the BIDS-EEG Dataset

Download the openly available dataset *High Density Resting State EEG of Phantom Limb Pain and Controls* (`ds006921`, CC0) from [OpenNeuro](https://doi.org/10.18112/openneuro.ds006921.v1.1.1) (or via [OpenNeuroDatasets/ds006921](https://github.com/OpenNeuroDatasets/ds006921) / [NEMAR](https://nemar.org/dataset/on006921)) and place it at `Data/ds006921/` relative to the repository root (matching `"RawDataPath": "../Data/ds006921"` in `code/params.json`).

### 2. Required MATLAB Toolboxes

Place the following supporting packages inside `code/Supporting functions/` (or update paths in `code/params.json`, `code/preprocessing.m`, `code/main_analysis.m`, and `code/exploratory_analysis.m`):

* **DISCOVER-EEG** (`discover-eeg-master`): [10.1038/s41597-023-02525-0](https://doi.org/10.1038/s41597-023-02525-0)
* **EEGLAB** (`eeglab2025.0.0` or later): [eeglab.org/download](https://eeglab.org/download/)
* **FieldTrip Toolbox**: [fieldtriptoolbox.org/download](https://www.fieldtriptoolbox.org/download/)
* **Brain Connectivity Toolbox** (`BCT/2019_03_03_BCT` or later): [sites.google.com/site/bctnet](https://sites.google.com/site/bctnet/)

> **Path note (Linux/macOS):** Check folder-name casing for `Fieldtrip toolbox` vs. `FieldTrip Toolbox` between `code/params.json` and the script headers in `code/main_analysis.m` / `code/exploratory_analysis.m`.

---

## Running the Analysis Pipeline

Set your MATLAB working directory to `code/` and run the scripts in order:

1. **Preprocessing & Feature Extraction (`code/preprocessing.m`)**
   * Imports the BIDS dataset (`Data/ds006921`), harmonizes electrodes to the common channel set (`commonChannels.txt`), applies the adapted DISCOVER-EEG pipeline (downsampling to 250 Hz, 0.25–0.75 Hz high-pass, ZapLine Plus, bad-channel & ASR artifact rejection, 5-repetition ICA with ICLabel, 5 s epochs with 50% overlap), extracts spectral/connectivity features, and copies session-level pain questionnaire metadata to `Data/Preprocessed/`.
2. **Pre-Registered Confirmatory Analyses (`code/main_analysis.m`)**
   * Runs linear mixed-effects models (`~ Amp + Pain + Age + Sex + (1|Subject)`) with subject-level bootstrap confidence intervals and sensitivity models for:
     * **RQ1:** Theta-band power + cluster-based permutation testing (CBPT) in the theta band
     * **RQ2:** Peak alpha frequency — both spectral maximum (`APF Max`) and center of gravity (`APF CoG`)
3. **Exploratory Analyses (`code/exploratory_analysis.m`)**
   * Runs CBPT across the alpha band and broader power spectrum, channel-wise spectral comparisons, and pain-intensity association analyses.

Generated figures and statistical outputs are saved under `Data/Preprocessed/analysis/figures` and `Data/Preprocessed/analysis/results`.

---

## Related Prior Work on This EEG Cohort

As documented in the [OSF preregistration](https://osf.io/rw2ma/), earlier subsets of this EEG dataset were analyzed in prior work investigating EEG biomarkers of phantom limb pain:

* **IEEE EMBC 2021:** Lendaro, E., Balouji, E., Baca, K., Azam Sheikh, M., & Ortiz-Catalan, M. (2021). Common Spatial Pattern EEG decomposition for Phantom Limb Pain detection. *43rd Annual International Conference of the IEEE Engineering in Medicine & Biology Society (EMBC)*, 726–729.
  * **DOI:** [10.1109/EMBC46164.2021.9630561](https://doi.org/10.1109/EMBC46164.2021.9630561) · **PubMed:** [PMID 34891394](https://pubmed.ncbi.nlm.nih.gov/34891394/) · **Open Full Text:** [Chalmers PDF](https://research.chalmers.se/publication/533207/file/533207_Fulltext.pdf) ([Record](https://research.chalmers.se/en/publication/533207))
* **ICPLP 2020:** Lendaro, E., & Ortiz-Catalan, M. (2020). *Towards EEG Signatures of Phantom Limb Pain*. Conference presentation at the International Conference on Phantom Limb Pain (ICPLP).
* **OHBM 2019:** Lendaro, E., & Ortiz-Catalan, M. (2019). *Alpha Oscillation in Phantom Limb Pain Patients: A Neuropathic Pain Signature*. Conference poster at the Organization for Human Brain Mapping (OHBM).
  * **Abstract:** [Chalmers PDF](https://research.chalmers.se/publication/513871/file/513871_AdditionalFile_8bee792d.pdf) ([Record](https://research.chalmers.se/en/publication/513871))

---

## Attribution & License

* **Analytic code, preregistration, and paper:** Authored by **Malin Ramne** and **Eva Lendaro** (preprocessing script adapted from DISCOVER-EEG by Cristina Gil, TUM), licensed under [Creative Commons Attribution 4.0 International (CC-BY 4.0)](LICENSE).
* **BIDS-EEG Dataset (`ds006921`):** Ramne, M., Damercheli, S., Apelgren, F., Pettersson, I., & Lendaro, E. — released under **CC0** on [OpenNeuro](https://doi.org/10.18112/openneuro.ds006921.v1.1.1).
