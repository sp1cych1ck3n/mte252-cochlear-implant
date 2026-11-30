% Run Phase2.m first: it saves Phase2Data.mat, which this script loads.
clear;
clc;

scriptDir = fileparts(mfilename('fullpath'));

% --------------- TASK 10 ----------------- %
% load only what we need so Phase 2's other variables (e.g. scriptDir) are not overwritten
load(fullfile(scriptDir, 'Phase2Data.mat'), 'N', 'edges', 'fs', 'envelopeSignal');

% compute the central frequency of each channel
centralFreq = zeros(1, N);
for n = 1:N
    lowCutOff = edges(n);
    highCutOff = edges(n+1);
    centralFreq(n) = sqrt(lowCutOff .* highCutOff);
end

% we don't care about the number of columns so we add not (~) operator
[numRows, ~] = size(envelopeSignal);

% time vector with the same length as the envelope signals
t = (0:numRows-1)' / fs;

% create a cosine signal for each channel, oscillating at the central freq of its bandpass filter
cosFuncs = zeros(numRows, N);
for m = 1:N
    cosFuncs(:, m) = cos(2*pi*centralFreq(m)*t);
end

% --------------- TASK 11 ----------------- %
% amplitude modulate the cosine of each channel using the envelope of that channel (Task 8)
ampModulated = zeros(numRows, N);
for k = 1:N
    ampModulated(:, k) = envelopeSignal(:, k) .* cosFuncs(:, k);
end

% --------------- TASK 12 ----------------- %
% initialized output signal to first column of ampModulated
outputSig = ampModulated(:, 1);

% summing all the output signals in ampModulated
for j = 2:N
    outputSig = outputSig + ampModulated(:, j);
end

% normalize the signal by the maximum of its absolute value
outputSig = outputSig/max(abs(outputSig));

% --------------- TASK 13 ----------------- %
% play the output sound
sound(outputSig, fs);

% write sound to a new file
audiowrite(fullfile(scriptDir, 'output_signal.wav'), outputSig, fs);
