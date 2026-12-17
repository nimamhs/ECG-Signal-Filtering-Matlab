%% =========================================================
%  Project: ECG Signal Filtering and Analysis
%  File: Design_Notch_Filter_05.m
%
%  Author: Nima Mohseni Azad
%  Field: Biomedical Engineering
%
%  Description:
%  Designs a digital IIR Notch filter to attenuate
%  power-line interference around 50 Hz.
%
%  Dataset:
%  ECG-ID Database - PhysioNet
%  https://physionet.org/content/ecgiddb/1.0.0/
%
%  Filter Specifications:
%  - Filter Type: IIR Notch
%  - Center Frequency: 50 Hz
%  - Quality Factor: 35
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

%% 2. Load ECG Data

dataFile = fullfile(analysisPath, ...
    '01_ECG_Loaded_Data.mat');

assert(isfile(dataFile), 'ECG data file not found.');

loadedData = load(dataFile);
Fs = loadedData.Fs;

fprintf('ECG data loaded successfully.\n');
fprintf('Sampling Frequency: %d Hz\n', Fs);

%% 3. Notch Filter Specifications

notchFrequency = 50;
qualityFactor = 35;

bandwidth = notchFrequency / qualityFactor;

normalizedFrequency = notchFrequency / (Fs/2);
normalizedBandwidth = bandwidth / (Fs/2);

%% 4. Design IIR Notch Filter

[bNotch, aNotch] = iirnotch( ...
    normalizedFrequency, normalizedBandwidth);

fprintf('\nNotch Filter Designed Successfully.\n');
fprintf('Center Frequency: %.2f Hz\n', notchFrequency);
fprintf('Quality Factor: %.2f\n', qualityFactor);
fprintf('Approximate Bandwidth: %.3f Hz\n', bandwidth);

%% 5. Calculate Frequency Response

[HNotch, frequency] = freqz(bNotch, aNotch, 8192, Fs);

magnitudeNotch_dB = 20*log10(abs(HNotch) + eps);

%% 6. Plot Frequency Response

figure('Color', 'w', ...
    'Name', 'Notch Filter Frequency Response');

plot(frequency, magnitudeNotch_dB, ...
    'b', 'LineWidth', 1.5);

hold on;

xline(notchFrequency, '--r', '50 Hz');

xlabel('Frequency (Hz)');
ylabel('Magnitude (dB)');

title('IIR Notch Filter Frequency Response');

grid on;
xlim([40 60]);
ylim([-80 5]);

%% 7. Save Frequency Response Figure

figurePath = fullfile(figuresPath, ...
    '07_Notch_Frequency_Response.png');

exportgraphics(gcf, figurePath, ...
    'Resolution', 300);

fprintf('\nNotch frequency response saved:\n%s\n', ...
    figurePath);

%% 8. Save Notch Filter Design Data

filterDataPath = fullfile(analysisPath, ...
    '06_Notch_Filter_Design.mat');

save(filterDataPath, ...
    'bNotch', 'aNotch', ...
    'notchFrequency', 'qualityFactor', ...
    'bandwidth', 'Fs', ...
    'HNotch', 'frequency', 'magnitudeNotch_dB');

fprintf('\nNotch filter design data saved successfully.\n');