%% =========================================================
%  Project: ECG Signal Filtering and Analysis
%  File: Design_Filters_02.m
%
%  Author: Nima Mohseni Azad
%  Field: Biomedical Engineering
%
%  Description:
%  Designs a Butterworth band-pass filter for ECG signal
%  processing and evaluates its frequency response.
%
%  Dataset:
%  ECG-ID Database - PhysioNet
%  https://physionet.org/content/ecgiddb/1.0.0/
%
%  Filter Specifications:
%  - Filter Type: Butterworth Band-pass
%  - Lower Cutoff: 0.5 Hz
%  - Upper Cutoff: 40 Hz
%  - Prototype Order: 2
%
%  Requirements:
%  - MATLAB R2022a or later
%  - Signal Processing Toolbox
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

if ~exist(figuresPath, 'dir')
    mkdir(figuresPath);
end

if ~exist(analysisPath, 'dir')
    mkdir(analysisPath);
end

%% 2. Load ECG Data

dataFile = fullfile(analysisPath, ...
    '01_ECG_Loaded_Data.mat');

assert(isfile(dataFile), 'ECG data file not found.');

loadedData = load(dataFile);

ecg_mV = loadedData.ecg_mV;
Fs = loadedData.Fs;

fprintf('ECG data loaded successfully.\n');
fprintf('Sampling Frequency: %d Hz\n', Fs);

%% 3. Butterworth Band-pass Specifications

filterOrder = 2;

lowCutoff = 0.5;
highCutoff = 40;

normalizedCutoffs = ...
    [lowCutoff highCutoff] / (Fs/2);

%% 4. Design Butterworth Filter

[b, a] = butter(filterOrder, ...
    normalizedCutoffs, 'bandpass');

fprintf('\nButterworth Filter Designed:\n');
fprintf('Prototype Order: %d\n', filterOrder);
fprintf('Lower Cutoff: %.2f Hz\n', lowCutoff);
fprintf('Upper Cutoff: %.2f Hz\n', highCutoff);

%% 5. Calculate Frequency Response

[H, frequency] = freqz(b, a, 4096, Fs);

magnitude_dB = 20*log10(abs(H));

%% 6. Plot Frequency Response

figure('Color', 'w', ...
    'Name', 'Butterworth Frequency Response');

plot(frequency, magnitude_dB, ...
    'b', 'LineWidth', 1.5);

hold on;

xline(lowCutoff, '--r', '0.5 Hz');
xline(highCutoff, '--r', '40 Hz');

yline(-3, '--k', '-3 dB');

xlabel('Frequency (Hz)');
ylabel('Magnitude (dB)');

title('Butterworth Band-pass Filter Frequency Response');

grid on;
xlim([0 80]);
ylim([-80 5]);

%% 7. Save Frequency Response Figure

figurePath = fullfile(figuresPath, ...
    '04_Butterworth_Frequency_Response.png');

exportgraphics(gcf, figurePath, 'Resolution', 300);

fprintf('\nFrequency response figure saved:\n%s\n', ...
    figurePath);

%% 8. Save Filter Design Data

filterDataPath = fullfile(analysisPath, ...
    '03_Butterworth_Filter_Design.mat');

save(filterDataPath, ...
    'b', 'a', 'filterOrder', ...
    'lowCutoff', 'highCutoff', ...
    'Fs', 'H', 'frequency', 'magnitude_dB');

fprintf('\nFilter design data saved successfully.\n');