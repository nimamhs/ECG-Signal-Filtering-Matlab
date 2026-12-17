%% =========================================================
%  Project: ECG Signal Filtering and Analysis
%  File: Compare_Filtering_Methods_08.m
%
%  Author: Nima Mohseni Azad
%  Field: Biomedical Engineering
%
%  Description:
%  Compares raw ECG, Butterworth filtered ECG,
%  and Notch filtered ECG in time and frequency domains.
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

rawData = load(fullfile(analysisPath, ...
    '01_ECG_Loaded_Data.mat'));

butterData = load(fullfile(analysisPath, ...
    '04_ECG_Filtered_Data.mat'));

notchData = load(fullfile(analysisPath, ...
    '07_Notch_Filtered_Data.mat'));

ecgRaw = rawData.ecg_mV;
ecgButter = butterData.ecgFiltered;
ecgNotch = notchData.ecgNotch;

Fs = rawData.Fs;

fprintf('All ECG signals loaded successfully.\n');

%% 3. Time Vector

time = (0:length(ecgRaw)-1)' / Fs;

%% 4. Time Domain Comparison

figure('Color', 'w', ...
    'Name', 'ECG Filtering Methods Comparison');

subplot(3,1,1);
plot(time, ecgRaw, 'k');
title('Raw ECG Signal');
ylabel('Amplitude (mV)');
grid on;
xlim([0 5]);

subplot(3,1,2);
plot(time, ecgButter, 'b');
title('Butterworth Filtered ECG');
ylabel('Amplitude (mV)');
grid on;
xlim([0 5]);

subplot(3,1,3);
plot(time, ecgNotch, 'r');
title('Notch Filtered ECG');
xlabel('Time (s)');
ylabel('Amplitude (mV)');
grid on;
xlim([0 5]);

timeFigure = fullfile(figuresPath, ...
    '10_Filtering_Methods_Time_Comparison.png');

exportgraphics(gcf, timeFigure, ...
    'Resolution', 300);

%% 5. PSD Calculation

windowLength = 2000;
overlapLength = 1000;
nfft = 4096;

[pxxRaw, f] = pwelch(ecgRaw, ...
    hamming(windowLength), overlapLength, nfft, Fs);

[pxxButter, fButter] = pwelch(ecgButter, ...
    hamming(windowLength), overlapLength, nfft, Fs);

[pxxNotch, fNotch] = pwelch(ecgNotch, ...
    hamming(windowLength), overlapLength, nfft, Fs);

assert(isequal(f, fButter, fNotch), ...
    'Frequency vectors do not match.');

%% 6. PSD Comparison

figure('Color', 'w', ...
    'Name', 'PSD Comparison of Filtering Methods');

plot(f, 10*log10(pxxRaw + eps), ...
    'Color', [0.6 0.6 0.6], 'LineWidth', 1);

hold on;

plot(f, 10*log10(pxxButter + eps), ...
    'b', 'LineWidth', 1.2);

plot(f, 10*log10(pxxNotch + eps), ...
    'r', 'LineWidth', 1.2);

xlabel('Frequency (Hz)');
ylabel('Power/Frequency (dB/Hz)');

title('PSD Comparison: Raw, Butterworth and Notch');

legend('Raw ECG', ...
    'Butterworth', ...
    'Notch');

grid on;
xlim([0 100]);

psdFigure = fullfile(figuresPath, ...
    '11_Filtering_Methods_PSD_Comparison.png');

exportgraphics(gcf, psdFigure, ...
    'Resolution', 300);

%% 7. Quantitative Comparison Around 50 Hz

frequencyRange = (f >= 48) & (f <= 52);

rawPeak = max(pxxRaw(frequencyRange));
butterPeak = max(pxxButter(frequencyRange));
notchPeak = max(pxxNotch(frequencyRange));

rawPeak_dB = 10*log10(rawPeak);
butterPeak_dB = 10*log10(butterPeak);
notchPeak_dB = 10*log10(notchPeak);

butterReduction_dB = rawPeak_dB - butterPeak_dB;
notchReduction_dB = rawPeak_dB - notchPeak_dB;

fprintf('\n===== 50 Hz Comparison =====\n');

fprintf('Raw Peak PSD: %.3f dB/Hz\n', rawPeak_dB);

fprintf('Butterworth Peak PSD: %.3f dB/Hz\n', ...
    butterPeak_dB);

fprintf('Notch Peak PSD: %.3f dB/Hz\n', ...
    notchPeak_dB);

fprintf('\nButterworth Peak Reduction: %.3f dB\n', ...
    butterReduction_dB);

fprintf('Notch Peak Reduction: %.3f dB\n', ...
    notchReduction_dB);

%% 8. Save Results

save(fullfile(analysisPath, ...
    '09_Filtering_Methods_Comparison.mat'), ...
    'ecgRaw', 'ecgButter', 'ecgNotch', ...
    'pxxRaw', 'pxxButter', 'pxxNotch', 'f', ...
    'rawPeak_dB', 'butterPeak_dB', 'notchPeak_dB', ...
    'butterReduction_dB', 'notchReduction_dB', 'Fs');

fprintf('\nComparison figures and data saved successfully.\n');