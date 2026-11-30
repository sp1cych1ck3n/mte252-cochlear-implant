% --------------- TASK 10 ----------------- %
% [N, rectifiedSignal] = getParameters();
load('Phase2Data.mat');

% compute the central frequency of each channel
centralFreq = zeros(1, N);
for n = 1:N
    lowCutOff = edges(n);
    highCutOff = edges(n+1);
    centralFreq(n) = sqrt(lowCutOff .* highCutOff);
end

% create array of cosine functions for each channel
cosFuncs = zeros(1, N);

% we don't care about the number of columns so we add not (~) operator
[numRows, ~] = size(rectifiedSignal);

% populate cosine functions array with central freq of bandpass filters
for m = 1:N
    cosFuncs(m) = cos(numRows*2*pi*centralFreq(n));
end

% --------------- TASK 11 ----------------- %
% amplitude modulate the signal using rectified signal of the channel
for k = 1:N
    ampModulated(:, k) = ammod(rectifiedSignal(:, k), centralFreq(k), 16000);
end

% initialized output signal to first row of ampModulated
outputSig = ampModulated(:, 1);

% summing all the output signals in ampModulated
for j = 2:N
    outputSig = outputSig + ampModulated(:, j);
end

% normalize the signal by the maximum of its absolute value
outputSig = outputSig/max(abs(outputSig));

% write sound to a new file
audiowrite('output_signal.wav', outputSig, 16000);

