# ECG Signal Filtering and Analysis

A MATLAB-based project for ECG signal processing, noise reduction, and filtering performance evaluation using the ECG-ID Database.

## Overview

Electrocardiogram (ECG) signals are often affected by different types of noise, including baseline wander, power-line interference, and high-frequency noise.

This project explores two digital filtering approaches to improve ECG signal quality:

- Butterworth bandpass filtering
- IIR Notch filtering

The project also compares filtering performance in both time and frequency domains.

## Dataset

The project uses the ECG-ID Database from PhysioNet.

Dataset source: https://physionet.org/content/ecgiddb/1.0.0/

The dataset is not included in this repository. See [data/README.md](data/README.md) for download and setup instructions.

## Filtering Methods

### 1. Butterworth Bandpass Filter
- Filter type: Butterworth
- Filter order: 4 (overall transfer function)
- Frequency range: 0.5–40 Hz
- Zero-phase filtering using `filtfilt`

### 2. Notch Filter
- Filter type: IIR Notch
- Center frequency: 50 Hz
- Quality factor (Q): 35
- Zero-phase filtering using `filtfilt`

## Project Structure

```text
ECG-Signal-Filtering-Matlab/
├── data/
│   └── README.md
├── scripts/
│   ├── Load_ECG_01.m
│   ├── Design_Filters_02.m
│   ├── Apply_Filter_03.m
│   ├── Compare_PSD_04.m
│   ├── Design_Notch_Filter_05.m
│   ├── Apply_Notch_Filter_06.m
│   ├── Compare_Notch_PSD_07.m
│   ├── Compare_Filtering_Methods_08.m
│   └── Evaluate_Filter_Performance_09.m
└── results/
    ├── figures/
    └── analysis/
```

## Results

The filtering methods were evaluated using time-domain signals, Power Spectral Density (PSD), and statistical measures.

The measured PSD peak reductions in the 48–52 Hz frequency band were:

| Method | PSD Peak Reduction |
|---|---:|
| Butterworth | 11.329 dB |
| Notch | 14.881 dB |

These values describe the reduction of the measured PSD peak in the selected frequency band. They do not establish clinical signal quality or SNR improvement.

## Tools and Technologies

- MATLAB
- Signal Processing Toolbox
- ECG-ID Database
- Welch Power Spectral Density (PSD)

## Author

**Nima Mohseni Azad**

Biomedical Engineering | Bioelectric

## License

This project is intended for educational and research purposes.

## Visual Results

### 1. Raw ECG Signal
![Raw ECG Signal](results/figures/01_Raw_ECG_Signal.png)

### 2. Raw vs. Butterworth Filtered ECG
![Raw vs Filtered ECG](results/figures/05_Raw_vs_Filtered_ECG.png)

### 3. Filtering Methods Comparison (PSD)
![Filtering Methods PSD Comparison](results/figures/11_Filtering_Methods_PSD_Comparison.png)

### 4. Filter Performance Evaluation
![Filter Performance Evaluation](results/figures/12_Filter_Performance_Evaluation.png)