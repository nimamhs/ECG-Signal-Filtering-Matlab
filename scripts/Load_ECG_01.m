%% =========================================================
%  Project: ECG Signal Filtering and Analysis
%  File: Load_ECG_01.m
%
%  Author: Nima Mohseni Azad
%  Field: Biomedical Engineering
%
%  Description:
%  Loads raw ECG data from the PhysioNet ECG-ID database,
%  extracts Lead I, converts digital values to mV,
%  and saves the initial ECG visualization and data.
%
%  Dataset:
%  ECG-ID Database
%  Source: PhysioNet
%  https://physionet.org/content/ecgiddb/1.0.0/
%
%  Input:
%  - rec_1.hea : ECG header file
%  - rec_1.dat : ECG signal data
%
%  Output:
%  - Raw ECG signal
%  - ECG signal in mV
%  - Time vector
%  - Initial ECG figure (PNG, 300 DPI)
%  - Processed data (MAT file)
%
%  Requirements:
%  - MATLAB R2022a or later
%  - Signal Processing Toolbox
%
%  =========================================================

clc;
clear;
close all;

%% 1. Project and Dataset Paths

projectPath = fileparts(fileparts(mfilename('fullpath')));

dataPath = fullfile(projectPath, ...
    'data', 'ECG-ID Dataset', 'Person_01');

assert(exist(dataPath, 'dir') == 7, ...
    'Dataset folder not found. Please check the project structure.');
%% 2. Read Header File

fid = fopen(fullfile(dataPath, 'rec_1.hea'), 'r');

assert(fid ~= -1, 'Header file not found.');

header = textscan(fid, '%s', 'Delimiter', '\n');
fclose(fid);

disp('ECG Header Information:');
disp(header{1});

%% 3. Read Raw ECG Data

fid = fopen(fullfile(dataPath, 'rec_1.dat'), ...
    'r', 'ieee-le');

assert(fid ~= -1, 'ECG data file not found.');

rawData = fread(fid, [2, Inf], 'int16');
fclose(fid);

%% 4. Display Data Information

fprintf('\nData Information:\n');

fprintf('Number of Channels: %d\n', size(rawData,1));
fprintf('Samples per Channel: %d\n', size(rawData,2));
fprintf('Total Samples: %d\n', numel(rawData));

%% 5. Extract Raw ECG Channel

ecgRaw = double(rawData(1,:))';

Fs = 500;

time = (0:length(ecgRaw)-1)' / Fs;

fprintf('\nRaw ECG Signal Information:\n');

fprintf('Number of Samples: %d\n', length(ecgRaw));
fprintf('Duration: %.2f seconds\n', ...
    length(ecgRaw) / Fs);

fprintf('Minimum Digital Value: %.2f\n', min(ecgRaw));
fprintf('Maximum Digital Value: %.2f\n', max(ecgRaw));
fprintf('Mean Digital Value: %.2f\n', mean(ecgRaw));

%% 6. Convert Digital Values to Physical Units (mV)

adcGain = 200;
adcZero = 0;

ecg_mV = (ecgRaw - adcZero) / adcGain;

fprintf('\nECG Signal in Physical Units:\n');

fprintf('Minimum: %.3f mV\n', min(ecg_mV));
fprintf('Maximum: %.3f mV\n', max(ecg_mV));
fprintf('Mean: %.3f mV\n', mean(ecg_mV));

%% 7. Plot Raw ECG Signal

figure('Color', 'w', 'Name', 'Raw ECG Signal');

plot(time, ecg_mV, 'k', 'LineWidth', 1);

xlabel('Time (s)');
ylabel('Amplitude (mV)');
title('Raw ECG Signal - Lead I');

grid on;
xlim([0 20]);

%% 8. Define Project Output Directories

resultsPath = fullfile(projectPath, 'results');

figuresPath = fullfile(resultsPath, 'figures');
analysisPath = fullfile(resultsPath, 'analysis');

% Create directories if they do not exist

if ~exist(figuresPath, 'dir')
    mkdir(figuresPath);
end

if ~exist(analysisPath, 'dir')
    mkdir(analysisPath);
end

%% 9. Save ECG Figure

figurePath = fullfile(figuresPath, ...
    '01_Raw_ECG_Signal.png');

exportgraphics(gcf, figurePath, 'Resolution', 300);

fprintf('\nFigure saved successfully:\n%s\n', figurePath);

%% 10. Save Processed ECG Data

dataFile = fullfile(analysisPath, ...
    '01_ECG_Loaded_Data.mat');

save(dataFile, ...
    'ecgRaw', 'ecg_mV', 'time', 'Fs', ...
    'rawData', 'adcGain', 'adcZero');

fprintf('\nProcessed data saved successfully:\n%s\n', dataFile);


%% 11. Validate Raw ECG Data

% Expected values from the ECG header
expectedFirstSample = -17;
expectedChecksum = 17532;

% Calculate checksum
checksum = mod(sum(int64(rawData(1,:))), 65536);

if checksum >= 32768
    checksum = checksum - 65536;
end

% Display validation results
fprintf('\nECG Data Validation:\n');

fprintf('First Sample: %d\n', rawData(1,1));
fprintf('Expected First Sample: %d\n', expectedFirstSample);

fprintf('Calculated Checksum: %d\n', checksum);
fprintf('Expected Checksum: %d\n', expectedChecksum);

assert(rawData(1,1) == expectedFirstSample, ...
    'First sample validation failed.');

assert(checksum == expectedChecksum, ...
    'Checksum validation failed.');

fprintf('ECG data validation successful.\n');

%% 12. Plot ECG in a Short Time Window

figure('Color', 'w', 'Name', 'ECG Detail');

plot(time, ecg_mV, 'k', 'LineWidth', 1);

xlabel('Time (s)');
ylabel('Amplitude (mV)');
title('Raw ECG Signal - Detailed View');

grid on;
xlim([0 5]);

%% Save ECG Loading Report

reportPath = fullfile(analysisPath, ...
    '01_ECG_Loading_Report.txt');

fid = fopen(reportPath, 'w');

assert(fid ~= -1, 'Cannot create report file.');

fprintf(fid, 'ECG SIGNAL LOADING REPORT\n');
fprintf(fid, '==========================\n\n');

fprintf(fid, 'Dataset: PhysioNet ECG-ID\n');
fprintf(fid, 'Record: Person_01 / rec_1\n');
fprintf(fid, 'Channel: ECG I (Raw)\n\n');

fprintf(fid, 'Sampling Frequency: %d Hz\n', Fs);
fprintf(fid, 'Number of Samples: %d\n', length(ecgRaw));
fprintf(fid, 'Duration: %.2f seconds\n', length(ecgRaw)/Fs);

fprintf(fid, '\nSignal Statistics:\n');
fprintf(fid, 'Minimum: %.4f mV\n', min(ecg_mV));
fprintf(fid, 'Maximum: %.4f mV\n', max(ecg_mV));
fprintf(fid, 'Mean: %.4f mV\n', mean(ecg_mV));

fprintf(fid, '\nData Validation:\n');
fprintf(fid, 'First Sample: %d\n', rawData(1,1));
fprintf(fid, 'Checksum: %d\n', checksum);
fprintf(fid, 'Validation: Successful\n');

fclose(fid);

fprintf('\nReport saved: %s\n', reportPath);

%% Save Detailed ECG Figure

detailFigurePath = fullfile(figuresPath, ...
    '02_Raw_ECG_Detail.png');

exportgraphics(gcf, detailFigurePath, ...
    'Resolution', 300);

fprintf('\nDetailed ECG figure saved:\n%s\n', ...
    detailFigurePath);

%% 13. Frequency Domain Analysis (PSD)

% Welch method parameters
windowLength = 2000;
overlapLength = 1000;
nfft = 4096;

% Calculate Power Spectral Density
[pxx, f] = pwelch(ecg_mV, ...
    hamming(windowLength), ...
    overlapLength, nfft, Fs);

%% Plot PSD

figure('Color', 'w', 'Name', 'ECG Power Spectral Density');

plot(f, 10*log10(pxx), 'k', 'LineWidth', 1);

xlabel('Frequency (Hz)');
ylabel('Power/Frequency (dB/Hz)');
title('Power Spectral Density of Raw ECG');

grid on;
xlim([0 100]);

%% Save PSD Figure

psdFigurePath = fullfile(figuresPath, ...
    '03_Raw_ECG_PSD.png');

exportgraphics(gcf, psdFigurePath, 'Resolution', 300);

fprintf('\nPSD figure saved:\n%s\n', psdFigurePath);

%% Save PSD Data

save(fullfile(analysisPath, '02_ECG_PSD_Data.mat'), ...
    'pxx', 'f', 'windowLength', 'overlapLength', 'nfft', 'Fs');

fprintf('PSD data saved successfully.\n');

%% 14. Analyze Power-Line Interference

% Search for the dominant peak around 50 Hz
frequencyRange = (f >= 48) & (f <= 52);

[peakPower, peakIndex] = max(pxx(frequencyRange));

frequencyValues = f(frequencyRange);
peakFrequency = frequencyValues(peakIndex);

peakPower_dB = 10*log10(peakPower);

fprintf('\nPower-Line Interference Analysis:\n');
fprintf('Peak Frequency: %.3f Hz\n', peakFrequency);
fprintf('Peak PSD: %.3f dB/Hz\n', peakPower_dB);

%% Save Analysis Results

save(fullfile(analysisPath, '02_ECG_PSD_Data.mat'), ...
    'peakFrequency', 'peakPower_dB', '-append');

%% Append Results to Loading Report

reportPath = fullfile(analysisPath, ...
    '01_ECG_Loading_Report.txt');

fid = fopen(reportPath, 'a');

assert(fid ~= -1, 'Cannot open report file.');

fprintf(fid, '\n\nPOWER-LINE INTERFERENCE ANALYSIS\n');
fprintf(fid, '================================\n');
fprintf(fid, 'Peak Frequency: %.3f Hz\n', peakFrequency);
fprintf(fid, 'Peak PSD: %.3f dB/Hz\n', peakPower_dB);

fclose(fid);

fprintf('\nPSD analysis results saved successfully.\n');