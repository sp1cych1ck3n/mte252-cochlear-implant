% Runs the full processor (Tasks 4-13) on every audio file in MTE252_Task2.
% Self-contained: needs no other .m files. Outputs go to Output_Files.
clear;
clc;

scriptDir = fileparts(mfilename('fullpath'));
N = 10;               % number of channels
playSound = true;     % set to false to skip playback

inputFiles = [dir(fullfile(scriptDir, 'MTE252_Task2', '*.mp3')); ...
              dir(fullfile(scriptDir, 'MTE252_Task2', '*.wav'))];
if isempty(inputFiles)
    error('No audio files found in MTE252_Task2. Check the folder and your current folder in MATLAB.');
end

outFolder = fullfile(scriptDir, 'Output_Files');
if ~exist(outFolder, 'dir')
    mkdir(outFolder);
end

% Task 4: edges (logarithmic spacing), top edge kept below Nyquist (fs/2 = 8000 Hz)
edges = logspace(log10(100), log10(7900), N + 1);

% central frequency of each channel
centralFreq = sqrt(edges(1:N) .* edges(2:N+1));

for f = 1:length(inputFiles)
    currentFile = inputFiles(f).name;
    fprintf('Processing %d/%d: %s\n', f, length(inputFiles), currentFile);

    % read the file, convert to mono, resample to 16 kHz
    [audioData, fs] = audioread(fullfile(inputFiles(f).folder, currentFile));
    mono = sum(audioData, 2);
    if fs > 16000
        mono = resample(mono, 16000, fs);
        fs = 16000;
    elseif fs < 16000
        fprintf('%s is below 16 kHz, redo step 3.1. Skipping...\n', currentFile);
        continue
    end

    % Task 5: filter the signal through every channel
    filteredSignal = zeros(length(mono), N);
    for i = 1:N
        normalized = [edges(i), edges(i+1)] / (fs / 2);
        [b, a] = butter(2, normalized, 'bandpass');
        filteredSignal(:, i) = filter(b, a, mono);
    end

    % Task 7: rectify
    rectifiedSignal = abs(filteredSignal);

    % Task 8: envelopes using a lowpass filter with 400 Hz cutoff
    [envelopeB, envelopeA] = butter(2, 400 / (fs / 2), 'low');
    envelopeSignal = filter(envelopeB, envelopeA, rectifiedSignal);

    % Task 10: a cosine for each channel at that channel's central frequency
    numRows = size(envelopeSignal, 1);
    t = (0:numRows-1)' / fs;
    cosFuncs = zeros(numRows, N);
    for m = 1:N
        cosFuncs(:, m) = cos(2*pi*centralFreq(m)*t);
    end

    % Task 11: amplitude modulate each channel's cosine with that channel's envelope
    ampModulated = envelopeSignal .* cosFuncs;

    % Task 12: sum all channels and normalize by the maximum absolute value
    outputSig = sum(ampModulated, 2);
    outputSig = outputSig / max(abs(outputSig));

    % Task 13: write the output sound to a new file, and play it
    [~, base] = fileparts(currentFile);
    audiowrite(fullfile(outFolder, [base '_out.wav']), outputSig, fs);

    if playSound
        sound(outputSig, fs);
        pause(length(outputSig) / fs);
    end
end

fprintf('Done. Output files are in %s\n', outFolder);
