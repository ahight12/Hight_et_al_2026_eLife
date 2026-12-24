# Hight et al. 2026, eLife — analysis code

Analysis code for:

> Hight AE, Insanally MN, Scarpa JK, Cheng Y-S, Trumpis M, Viventi J, Svirsky MA, Froemke RC (2026)
> *Distinct cortical encoding of acoustic and electrical cochlear stimulation.* eLife.

Data and statistics behind the figures are deposited at Zenodo:
<https://zenodo.org/records/19636556>

## Requirements

- MATLAB R2021b or later
- **Signal Processing Toolbox** — `butter`, `filtfilt`, `decimate`
- **Statistics and Machine Learning Toolbox** — `pca`, `fitglme`
- **Tensor Toolbox for MATLAB**, version 3.6 — `tensor`, `cp_als`
  (third party, not included here: <https://www.tensortoolbox.org>)

  > Bader BW, Kolda TG et al. (2023) Tensor Toolbox for MATLAB, Version 3.6.

## Contents

| File | What it does |
|---|---|
| `extractHighGamma.m` | Band-passes 70–140 Hz, rectifies, rejects artifacts above 5x the 90th percentile by interpolation, and returns the squared envelope averaged in a 20 ms moving window |
| `identifyNoisyTrials.m` | Flags trials outside the 20–300 microvolt RMS window used for inclusion |
| `cogAnalyze.m` | Center-of-gravity analysis of tuning on a circular frequency domain; returns preferred stimulus, amplitude, FWHM and tuning norm |
| `estFactors_TCA.m` | Tensor component analysis (CP decomposition) of the trials x sites x time tensor |
| `info_log2.m` | Mutual information in bits from a confusion matrix |

## Note on third-party code

The ECAP acquisition routines used for the measurements in Figure 1—figure supplement 1
drive the implant through Cochlear's Nucleus Implant Communicator (NIC) research interface.
NIC is licensed separately by Cochlear Ltd. and is not redistributed here, so those routines
cannot be run without a NIC licence of your own.

## License

MIT — see [LICENSE](LICENSE).
