%% =========================================================
%  Project: ECG Signal Filtering and Analysis
%  File: Compare_Notch_PSD_07.m
%
%  Author: Nima Mohseni Azad
%  Field: Biomedical Engineering
%
%  Description:
%  Compares the Power Spectral Density of raw and
%  Notch-filtered ECG signals.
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

%% 2. Load Data

rawFile = fullfile(analysisPath, ...
    '01_ECG_Loaded_Data.mat');

notchFile = fullfile(analysisPath, ...
    '07_Notch_Filtered_Data.mat');

assert(isfile(rawFile), 'Raw ECG data not found.');
assert(isfile(notchFile), 'Notch filtered data not found.');

rawData = load(rawFile);
notchData = load(notchFile);

ecgRaw = rawData.ecg_mV;
ecgNotch = notchData.ecgNotch;
Fs = rawData.Fs;

fprintf('Raw and Notch filtered ECG data loaded.\n');

%% 3. PSD Calculation

windowLength = 2000;
overlapLength = 1000;
nfft = 4096;

[pxxRaw, f] = pwelch(ecgRaw, ...
    hamming(windowLength), ...
    overlapLength, nfft, Fs);

[pxxNotch, fNotch] = pwelch(ecgNotch, ...
    hamming(windowLength), ...
    overlapLength, nfft, Fs);

assert(isequal(f, fNotch), ...
    'Frequency vectors do not match.');

rawPSD_dB = 10*log10(pxxRaw + eps);
notchPSD_dB = 10*log10(pxxNotch + eps);

%% 4. Plot PSD Comparison

figure('Color', 'w', ...
    'Name', 'Raw vs Notch PSD Comparison');

subplot(2,1,1);

plot(f, rawPSD_dB, ...
    'Color', [0.6 0.6 0.6], ...
    'LineWidth', 1);

hold on;

plot(f, notchPSD_dB, ...
    'b', 'LineWidth', 1.2);

xlabel('Frequency (Hz)');
ylabel('Power/Frequency (dB/Hz)');
title('Full PSD Comparison');

legend('Raw ECG', 'Notch Filtered ECG');
grid on;
xlim([0 100]);

subplot(2,1,2);

plot(f, rawPSD_dB, ...
    'Color', [0.6 0.6 0.6], ...
    'LineWidth', 1);

hold on;

plot(f, notchPSD_dB, ...
    'b', 'LineWidth', 1.2);

xlabel('Frequency (Hz)');
ylabel('Power/Frequency (dB/Hz)');
title('Detailed View Around 50 Hz');

legend('Raw ECG', 'Notch Filtered ECG');
grid on;
xlim([45 55]);

%% 5. Save Figure

figurePath = fullfile(figuresPath, ...
    '09_Raw_vs_Notch_PSD.png');

exportgraphics(gcf, figurePath, ...
    'Resolution', 300);

fprintf('\nPSD comparison figure saved:\n%s\n', ...
    figurePath);

%% 6. Analyze 50 Hz Region

frequencyRange = (f >= 48) & (f <= 52);

rawRegion = pxxRaw(frequencyRange);
notchRegion = pxxNotch(frequencyRange);

rawPeak = max(rawRegion);
notchPeak = max(notchRegion);

rawPeak_dB = 10*log10(rawPeak);
notchPeak_dB = 10*log10(notchPeak);

peakReduction_dB = rawPeak_dB - notchPeak_dB;

fprintf('\n50 Hz Region Analysis:\n');

fprintf('Raw Peak PSD: %.3f dB/Hz\n', rawPeak_dB);
fprintf('Notch Peak PSD: %.3f dB/Hz\n', notchPeak_dB);
fprintf('Peak Reduction: %.3f dB\n', peakReduction_dB);

%% 7. Save Analysis Data

save(fullfile(analysisPath, ...
    '08_Notch_PSD_Comparison_Data.mat'), ...
    'pxxRaw', 'pxxNotch', 'f', ...
    'rawPSD_dB', 'notchPSD_dB', ...
    'rawPeak_dB', 'notchPeak_dB', ...
    'peakReduction_dB', 'Fs');

fprintf('\nNotch PSD comparison data saved successfully.\n');