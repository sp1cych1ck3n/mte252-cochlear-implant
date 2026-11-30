
clear;
clc;

scriptDir = fileparts(mfilename('fullpath'));

% Input and output folders
inputFolder = fullfile(scriptDir, 'MTE252_audio_files');
outputFolder = fullfile(scriptDir, 'Processed_audio_files');

% Create output folder if it does not exist
if ~exist(outputFolder, 'dir')
    mkdir(outputFolder);
end

% Find all audio files
audioFiles = [
    dir(fullfile(inputFolder, '*.mp3'));
    dir(fullfile(inputFolder, '*.wav'));
    dir(fullfile(inputFolder, '*.m4a'));
    dir(fullfile(inputFolder, '*.flac'))
];

% Design parameters
N = 30;
fs = 16000;
envelopeCutoff = 800;

edges = linspace(100, 7900, N + 1);

% Loop through every audio file
for fileIdx = 1:length(audioFiles)

    fileName = audioFiles(fileIdx).name;
    filePath = fullfile(inputFolder, fileName);

    fprintf('Processing: %s\n', fileName);

    % --------------- LOAD AUDIO ----------------- %

    [mono, SR] = load_audio(filePath);

    % --------------- TASK 5 ----------------- %
    % Filter each signal through every channel

    filteredSignal = zeros(length(mono), N);

    for i = 1:N
        normalized = [edges(i), edges(i+1)] / (fs/2);

        [b, a] = butter(2, normalized, 'bandpass');

        filteredSignal(:, i) = filter(b, a, mono);
    end

    % --------------- TASK 7 ----------------- %
    % Rectify the filtered signals

    rectifiedSignal = abs(filteredSignal);

    % --------------- TASK 8 ----------------- %
    % Extract the envelopes

    [envelopeB, envelopeA] = butter(2, ...
        envelopeCutoff / (fs/2), 'low');

    envelopeSignal = filter(envelopeB, envelopeA, ...
        rectifiedSignal);

    % --------------- TASK 10 ----------------- %
    % Compute the central frequency of each channel

    centralFreq = zeros(1, N);

    for n = 1:N
        lowCutOff = edges(n);
        highCutOff = edges(n+1);

        centralFreq(n) = sqrt(lowCutOff * highCutOff);
    end

    [numRows, ~] = size(envelopeSignal);

    % Create time vector
    t = (0:numRows-1)' / fs;

    % Create cosine signal for each channel
    cosFuncs = zeros(numRows, N);

    for m = 1:N
        cosFuncs(:, m) = cos(2*pi*centralFreq(m)*t);
    end

    % --------------- TASK 11 ----------------- %
    % Amplitude modulation

    ampModulated = zeros(numRows, N);

    for k = 1:N
        ampModulated(:, k) = envelopeSignal(:, k) ...
            .* cosFuncs(:, k);
    end

    % --------------- TASK 12 ----------------- %
    % Sum all amplitude-modulated signals

    outputSig = ampModulated(:, 1);

    for j = 2:N
        outputSig = outputSig + ampModulated(:, j);
    end

    % Normalize the output signal
    if max(abs(outputSig)) > 0
        outputSig = outputSig / max(abs(outputSig));
    end

    % --------------- TASK 13 ----------------- %

    % Play the reconstructed audio
    player = audioplayer(outputSig, fs);
    playblocking(player);

    % Get original filename without extension
    [~, baseName, ext] = fileparts(fileName);

    % Create a unique output filename
    outputName = [baseName, '_', ext(2:end), '_processed.wav'];

    % Save the reconstructed audio
    audiowrite(fullfile(outputFolder, outputName), ...
        outputSig, fs);

    fprintf('Saved: %s\n\n', outputName);

end

disp('All audio files have been processed.');

% --------------- AUDIO LOADING FUNCTION ----------------- %

function [mono, SR] = load_audio(filePath)

    [audioData, SR] = audioread(filePath);

    % Convert to mono
    mono = mean(audioData, 2);

    % Ensure sampling rate is 16 kHz
    if SR ~= 16000
        mono = resample(mono, 16000, SR);
        SR = 16000;
    end

end
