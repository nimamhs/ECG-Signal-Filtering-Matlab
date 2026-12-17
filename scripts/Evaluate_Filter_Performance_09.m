clc;
clear;
close all;

%% Project Information
% Project: ECG Signal Filtering and Analysis
% File: Evaluate_Filter_Performance_09.m
% Author: Nima Mohseni Azad
% Field: Biomedical Engineering
% Dataset: PhysioNet ECG-ID
% Description:
% Evaluates and compares ECG signals processed using
% Butterworth and Notch filters.
%
% MATLAB Version: R2022a or later

%% Project Directories

projectPath = fileparts(fileparts(mfilename('fullpath')));

resultsPath = fullfile(projectPath, 'results');
figuresPath = fullfile(resultsPath, 'figures');
analysisPath = fullfile(resultsPath, 'analysis');

%% Load Data
rawData = load(fullfile(analysisPath, ...
    '01_ECG_Loaded_Data.mat'));

butterData = load(fullfile(analysisPath, ...
    '04_ECG_Filtered_Data.mat'));

notchData = load(fullfile(analysisPath, ...
    '07_Notch_Filtered_Data.mat'));

%% Extract Signals
raw = rawData.ecg_mV(:);
butterworth = butterData.ecgFiltered(:);
notch = notchData.ecgNotch(:);

Fs = double(rawData.Fs);
time = rawData.time(:);

%% Check Signal Lengths
if length(raw) ~= length(butterworth) || ...
   length(raw) ~= length(notch)

    error('The ECG signals must have equal lengths.');
end

%% Time-Domain Statistical Analysis
RMS_Raw = sqrt(mean(raw.^2));
RMS_Butterworth = sqrt(mean(butterworth.^2));
RMS_Notch = sqrt(mean(notch.^2));

STD_Raw = std(raw);
STD_Butterworth = std(butterworth);
STD_Notch = std(notch);

Mean_Raw = mean(raw);
Mean_Butterworth = mean(butterworth);
Mean_Notch = mean(notch);

%% Correlation Analysis
Corr_Butterworth = corr(raw, butterworth);
Corr_Notch = corr(raw, notch);

%% Frequency-Domain Analysis
windowLength = 2000;
overlapLength = 1000;
nfft = 4096;

[P_raw, f] = pwelch(raw, ...
    windowLength, overlapLength, nfft, Fs);

[P_butter, ~] = pwelch(butterworth, ...
    windowLength, overlapLength, nfft, Fs);

[P_notch, ~] = pwelch(notch, ...
    windowLength, overlapLength, nfft, Fs);

%% Power Line Interference Analysis
frequencyBand = (f >= 48 & f <= 52);

Raw_Peak = max(10*log10(P_raw(frequencyBand)));
Butterworth_Peak = max(10*log10(P_butter(frequencyBand)));
Notch_Peak = max(10*log10(P_notch(frequencyBand)));

Butterworth_Reduction = Raw_Peak - Butterworth_Peak;
Notch_Reduction = Raw_Peak - Notch_Peak;

%% Create Results Table
Method = {'Raw'; 'Butterworth'; 'Notch'};

RMS = [RMS_Raw; RMS_Butterworth; RMS_Notch];
Standard_Deviation = [STD_Raw; STD_Butterworth; STD_Notch];
Mean = [Mean_Raw; Mean_Butterworth; Mean_Notch];

resultsTable = table(Method, RMS, ...
    Standard_Deviation, Mean);

%% Display Results
disp('======================================');
disp('ECG FILTER PERFORMANCE EVALUATION');
disp('======================================');

disp(resultsTable);

fprintf('\nCorrelation with Raw ECG:\n');
fprintf('Butterworth: %.4f\n', Corr_Butterworth);
fprintf('Notch: %.4f\n', Corr_Notch);

fprintf('\nPower Line Interference (48-52 Hz):\n');
fprintf('Raw Peak: %.3f dB/Hz\n', Raw_Peak);
fprintf('Butterworth Peak: %.3f dB/Hz\n', Butterworth_Peak);
fprintf('Notch Peak: %.3f dB/Hz\n', Notch_Peak);

fprintf('\nPeak PSD Reduction:\n');
fprintf('Butterworth: %.3f dB\n', Butterworth_Reduction);
fprintf('Notch: %.3f dB\n', Notch_Reduction);

%% Plot PSD Comparison

figure('Name', 'ECG Filtering Performance Evaluation', ...
    'Position', [100 100 1100 750]);

% Full Frequency Spectrum
subplot(2,1,1);

plot(f, 10*log10(P_raw), 'k', 'LineWidth', 1);
hold on;
plot(f, 10*log10(P_butter), 'b', 'LineWidth', 1);
plot(f, 10*log10(P_notch), 'r', 'LineWidth', 1);

xlim([0 100]);
xlabel('Frequency (Hz)');
ylabel('Power/Frequency (dB/Hz)');
title('Full ECG Power Spectral Density');

legend('Raw ECG', 'Butterworth', 'Notch');
grid on;

% Zoomed Frequency Range
subplot(2,1,2);

plot(f, 10*log10(P_raw), 'k', 'LineWidth', 1.2);
hold on;
plot(f, 10*log10(P_butter), 'b', 'LineWidth', 1.2);
plot(f, 10*log10(P_notch), 'r', 'LineWidth', 1.2);

xlim([45 55]);
xlabel('Frequency (Hz)');
ylabel('Power/Frequency (dB/Hz)');
title('Zoomed PSD Comparison (45-55 Hz)');

legend('Raw ECG', 'Butterworth', 'Notch');
grid on;

sgtitle('ECG Filtering Performance Comparison');

exportgraphics(gcf, ...
    fullfile(figurePath, '12_Filter_Performance_Evaluation.png'), ...
    'Resolution', 300);

%% Save Evaluation Results
save(fullfile(analysisPath, ...
    '10_Filter_Performance_Results.mat'), ...
    'resultsTable', ...
    'Corr_Butterworth', 'Corr_Notch', ...
    'Raw_Peak', 'Butterworth_Peak', 'Notch_Peak', ...
    'Butterworth_Reduction', 'Notch_Reduction', ...
    'RMS_Raw', 'RMS_Butterworth', 'RMS_Notch', ...
    'STD_Raw', 'STD_Butterworth', 'STD_Notch', ...
    'Fs', 'f');

writetable(resultsTable, fullfile(analysisPath, ...
    '10_Filter_Performance_Results.csv'));

%% Save Text Report
reportPath = fullfile(analysisPath, ...
    '10_Filter_Performance_Report.txt');

fid = fopen(reportPath, 'w');

if fid == -1
    error('Unable to create the evaluation report.');
end

fprintf(fid, 'ECG FILTER PERFORMANCE EVALUATION\n');
fprintf(fid, '====================================\n\n');

fprintf(fid, 'Sampling Frequency: %.1f Hz\n\n', Fs);

fprintf(fid, 'Time-Domain Statistics:\n');
fprintf(fid, 'Raw RMS: %.6f mV\n', RMS_Raw);
fprintf(fid, 'Butterworth RMS: %.6f mV\n', RMS_Butterworth);
fprintf(fid, 'Notch RMS: %.6f mV\n\n', RMS_Notch);

fprintf(fid, 'Correlation with Raw ECG:\n');
fprintf(fid, 'Butterworth: %.4f\n', Corr_Butterworth);
fprintf(fid, 'Notch: %.4f\n\n', Corr_Notch);

fprintf(fid, 'Peak PSD in 48-52 Hz:\n');
fprintf(fid, 'Raw: %.3f dB/Hz\n', Raw_Peak);
fprintf(fid, 'Butterworth: %.3f dB/Hz\n', Butterworth_Peak);
fprintf(fid, 'Notch: %.3f dB/Hz\n\n', Notch_Peak);

fprintf(fid, 'Peak PSD Reduction:\n');
fprintf(fid, 'Butterworth: %.3f dB\n', Butterworth_Reduction);
fprintf(fid, 'Notch: %.3f dB\n', Notch_Reduction);

fprintf(fid, '\nNote: These measurements are descriptive.\n');
fprintf(fid, 'They do not establish clinical performance or SNR improvement.\n');

fclose(fid);

%% Completion Message
fprintf('\nEvaluation completed successfully.\n');
fprintf('Results saved in the project results folder.\n');