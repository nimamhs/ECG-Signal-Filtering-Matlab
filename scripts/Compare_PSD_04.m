%% =========================================================
%  Project: ECG Signal Filtering and Analysis
%  File: Compare_PSD_04.m
%
%  Author: Nima Mohseni Azad
%  Field: Biomedical Engineering
%
%  Description:
%  Compares the Power Spectral Density (PSD) of raw and
%  filtered ECG signals and evaluates attenuation near 50 Hz.
%
%  =========================================================

clc;
clear;
close all;

%% 1. Project Directories

projectPath = fileparts(fileparts(mfilename('fullpath')));

resultsPath = fullfile(projectPath, 'results');
figuresPath = fullfile(resultsPath, 'figures');
analysisPath = fullfile(resultsPath, 'analysis');

%% 2. Load ECG Data

rawFile = fullfile(analysisPath, ...
    '01_ECG_Loaded_Data.mat');

filteredFile = fullfile(analysisPath, ...
    '04_ECG_Filtered_Data.mat');

assert(isfile(rawFile), 'Raw ECG data not found.');
assert(isfile(filteredFile), 'Filtered ECG data not found.');

rawData = load(rawFile);
filteredData = load(filteredFile);

ecgRaw = rawData.ecg_mV;
ecgFiltered = filteredData.ecgFiltered;
Fs = rawData.Fs;

%% 3. PSD Parameters

windowLength = 2000;
overlapLength = 1000;
nfft = 4096;

%% 4. Calculate PSD

[pxxRaw, f] = pwelch(ecgRaw, ...
    hamming(windowLength), ...
    overlapLength, nfft, Fs);

[pxxFiltered, fFiltered] = pwelch(ecgFiltered, ...
    hamming(windowLength), ...
    overlapLength, nfft, Fs);

assert(isequal(f, fFiltered), ...
    'Frequency vectors do not match.');

%% 5. Plot PSD Comparison

figure('Color', 'w', ...
    'Name', 'Raw vs Filtered ECG PSD');

plot(f, 10*log10(pxxRaw), ...
    'Color', [0.6 0.6 0.6], ...
    'LineWidth', 1);

hold on;

plot(f, 10*log10(pxxFiltered), ...
    'b', 'LineWidth', 1.3);

xlabel('Frequency (Hz)');
ylabel('Power/Frequency (dB/Hz)');

title('Raw vs Filtered ECG - PSD Comparison');

legend('Raw ECG', 'Filtered ECG');

grid on;
xlim([0 100]);

%% 6. Save PSD Comparison Figure

psdFigurePath = fullfile(figuresPath, ...
    '06_Raw_vs_Filtered_PSD.png');

exportgraphics(gcf, psdFigurePath, ...
    'Resolution', 300);

fprintf('PSD comparison figure saved:\n%s\n', ...
    psdFigurePath);

%% 7. Analyze 50 Hz Region

frequencyRange = (f >= 48) & (f <= 52);

rawRegion = pxxRaw(frequencyRange);
filteredRegion = pxxFiltered(frequencyRange);

rawPeak = max(rawRegion);
filteredPeak = max(filteredRegion);

rawPeak_dB = 10*log10(rawPeak);
filteredPeak_dB = 10*log10(filteredPeak);

attenuation_dB = rawPeak_dB - filteredPeak_dB;

fprintf('\n50 Hz Region Analysis:\n');

fprintf('Raw Peak PSD: %.3f dB/Hz\n', rawPeak_dB);
fprintf('Filtered Peak PSD: %.3f dB/Hz\n', filteredPeak_dB);
fprintf('Peak Reduction: %.3f dB\n', attenuation_dB);

%% 8. Save Analysis Data

save(fullfile(analysisPath, ...
    '05_PSD_Comparison_Data.mat'), ...
    'pxxRaw', 'pxxFiltered', 'f', ...
    'rawPeak_dB', 'filteredPeak_dB', ...
    'attenuation_dB', 'Fs');

fprintf('\nPSD comparison data saved successfully.\n');