%% =========================================================
%  Project: ECG Signal Filtering and Analysis
%  File: Apply_Filter_03.m
%
%  Author: Nima Mohseni Azad
%  Field: Biomedical Engineering
%
%  Description:
%  Applies a Butterworth band-pass filter to the raw ECG
%  signal using zero-phase digital filtering.
%
%  Dataset:
%  ECG-ID Database - PhysioNet
%  https://physionet.org/content/ecgiddb/1.0.0/
%
%  Filter:
%  Butterworth Band-pass
%  Cutoff Frequencies: 0.5 - 40 Hz
%  Filtering Method: filtfilt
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

dataFile = fullfile(analysisPath, ...
    '01_ECG_Loaded_Data.mat');

assert(isfile(dataFile), 'ECG data file not found.');

loadedData = load(dataFile);

ecgRaw = loadedData.ecg_mV;
Fs = loadedData.Fs;

time = (0:length(ecgRaw)-1)' / Fs;

fprintf('Raw ECG data loaded successfully.\n');

%% 3. Load Filter Design

filterFile = fullfile(analysisPath, ...
    '03_Butterworth_Filter_Design.mat');

assert(isfile(filterFile), 'Filter design file not found.');

filterData = load(filterFile);

b = filterData.b;
a = filterData.a;

fprintf('Butterworth filter loaded successfully.\n');

%% 4. Apply Zero-Phase Filtering

ecgFiltered = filtfilt(b, a, ecgRaw);

fprintf('\nFiltering completed successfully.\n');

%% 5. Plot Raw and Filtered ECG

figure('Color', 'w', ...
    'Name', 'Raw vs Filtered ECG');

plot(time, ecgRaw, ...
    'Color', [0.65 0.65 0.65], ...
    'LineWidth', 0.8);

hold on;

plot(time, ecgFiltered, ...
    'b', 'LineWidth', 1);

xlabel('Time (s)');
ylabel('Amplitude (mV)');

title('Raw vs Filtered ECG Signal');

legend('Raw ECG', 'Filtered ECG');

grid on;
xlim([0 10]);

%% 6. Save Comparison Figure

comparisonFigurePath = fullfile(figuresPath, ...
    '05_Raw_vs_Filtered_ECG.png');

exportgraphics(gcf, comparisonFigurePath, ...
    'Resolution', 300);

fprintf('\nComparison figure saved:\n%s\n', ...
    comparisonFigurePath);

%% 7. Save Filtered ECG Data

filteredDataPath = fullfile(analysisPath, ...
    '04_ECG_Filtered_Data.mat');

save(filteredDataPath, ...
    'ecgRaw', 'ecgFiltered', 'Fs', 'time');

fprintf('\nFiltered ECG data saved:\n%s\n', ...
    filteredDataPath);

%% 8. Signal Statistics

fprintf('\nFiltered ECG Signal Information:\n');

fprintf('Minimum Amplitude: %.4f mV\n', ...
    min(ecgFiltered));

fprintf('Maximum Amplitude: %.4f mV\n', ...
    max(ecgFiltered));

fprintf('Mean Amplitude: %.4f mV\n', ...
    mean(ecgFiltered));

fprintf('\nAll operations completed successfully.\n');