%% =========================================================
%  Project: ECG Signal Filtering and Analysis
%  File: Apply_Notch_Filter_06.m
%
%  Author: Nima Mohseni Azad
%  Field: Biomedical Engineering
%
%  Description:
%  Applies the designed IIR Notch filter to raw ECG data
%  to attenuate power-line interference around 50 Hz.
%
%  Dataset: ECG-ID Database - PhysioNet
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

%% 2. Load Raw ECG Data

rawFile = fullfile(analysisPath, ...
    '01_ECG_Loaded_Data.mat');

assert(isfile(rawFile), 'Raw ECG data not found.');

rawData = load(rawFile);

ecgRaw = rawData.ecg_mV;
Fs = rawData.Fs;

fprintf('Raw ECG data loaded successfully.\n');

%% 3. Load Notch Filter Design

filterFile = fullfile(analysisPath, ...
    '06_Notch_Filter_Design.mat');

assert(isfile(filterFile), 'Notch filter design not found.');

filterData = load(filterFile);

bNotch = filterData.bNotch;
aNotch = filterData.aNotch;

fprintf('Notch filter loaded successfully.\n');

%% 4. Apply Notch Filter

ecgNotch = filtfilt(bNotch, aNotch, ecgRaw);

fprintf('\nNotch filtering completed successfully.\n');

%% 5. Display Signal Information

fprintf('\nNotch Filtered ECG Information:\n');

fprintf('Minimum Amplitude: %.4f mV\n', min(ecgNotch));
fprintf('Maximum Amplitude: %.4f mV\n', max(ecgNotch));
fprintf('Mean Amplitude: %.4f mV\n', mean(ecgNotch));

%% 6. Plot Raw vs Notch Filtered ECG

time = (0:length(ecgRaw)-1)' / Fs;

figure('Color', 'w', ...
    'Name', 'Raw vs Notch Filtered ECG');

plot(time, ecgRaw, ...
    'Color', [0.65 0.65 0.65], ...
    'LineWidth', 0.8);

hold on;

plot(time, ecgNotch, ...
    'b', 'LineWidth', 1.1);

xlabel('Time (s)');
ylabel('Amplitude (mV)');

title('Raw vs Notch Filtered ECG Signal');

legend('Raw ECG', 'Notch Filtered ECG');

grid on;
xlim([0 10]);

%% 7. Save Comparison Figure

figurePath = fullfile(figuresPath, ...
    '08_Raw_vs_Notch_ECG.png');

exportgraphics(gcf, figurePath, ...
    'Resolution', 300);

fprintf('\nComparison figure saved:\n%s\n', figurePath);

%% 8. Save Filtered ECG Data

outputFile = fullfile(analysisPath, ...
    '07_Notch_Filtered_Data.mat');

save(outputFile, ...
    'ecgRaw', 'ecgNotch', 'Fs', 'time', ...
    'bNotch', 'aNotch');

fprintf('\nNotch filtered ECG data saved:\n%s\n', ...
    outputFile);

fprintf('\nAll operations completed successfully.\n');