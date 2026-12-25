function [ecg_clean, ecg_noisy, t, fs, noise_info] = load_ecg(file_path, duration_sec, fs_expected)
% read ecg data, verify sampling rate, and build clean and noisy test signals
% supports mit-bih .dat (format 212), .csv/.txt, .mat, or synthetic fallback
% inputs:
%   file_path    - path to ecg file (optional, auto-searches data/ecg)
%   duration_sec - duration in seconds (default 10)
%   fs_expected  - expected sample rate in hz (default 360)
% outputs:
%   ecg_clean  - normalized clean reference ecg (1 x n)
%   ecg_noisy  - corrupted ecg with baseline, 50 hz, and emg noise (1 x n)
%   t          - time axis in seconds (1 x n)
%   fs         - verified sampling frequency in hz
%   noise_info - struct with source label and individual noise components

if nargin < 1
    file_path = '';
end
if nargin < 2 || isempty(duration_sec)
    duration_sec = 10;
end
if nargin < 3 || isempty(fs_expected)
    fs_expected = 360;
end

fs = fs_expected;
n_target = round(duration_sec * fs);

% verify standard 360 hz ecg sampling rate
if fs ~= 360
    warning('expected ecg sampling rate is 360 hz, got %.1f hz', fs);
end

% locate default ecg file inside data/ecg if no path is provided
if isempty(file_path)
    ecg_dir = fileparts(mfilename('fullpath'));
    data_dir = fullfile(ecg_dir, '..', 'Data', 'ECG');
    dat_file = fullfile(data_dir, '100.dat');
    csv_file = fullfile(data_dir, 'sample_ecg_360hz.csv');

    if exist(dat_file, 'file') == 2
        file_path = dat_file;
    elseif exist(csv_file, 'file') == 2
        file_path = csv_file;
    end
end

source_label = 'synthetic ecg';
raw_sig = [];

if ~isempty(file_path) && exist(file_path, 'file') == 2
    [~, fname, ext] = fileparts(file_path);
    ext = lower(ext);

    switch ext
        case '.dat'
            % decode mit-bih format 212 (3 bytes per 2 signed 12-bit samples)
            raw_sig = read_mitbih_212(file_path, n_target);
            source_label = [fname, ext];

        case {'.csv', '.txt'}
            % load numeric columns from csv/txt file
            data_mat = readmatrix(file_path);
            if size(data_mat, 2) >= 2
                % use second column when file stores [time, ecg]
                raw_sig = data_mat(:, 2).';
            else
                raw_sig = data_mat(:).';
            end
            source_label = [fname, ext];

        case '.mat'
            % load ecg vector from mat file (supports ecg or physionet val)
            s = load(file_path);
            if isfield(s, 'ecg')
                raw_sig = double(s.ecg(:).');
            elseif isfield(s, 'val')
                raw_sig = double(s.val(1, :));
            else
                fnames = fieldnames(s);
                raw_sig = double(s.(fnames{1})(:).');
            end
            if isfield(s, 'fs') && ~isempty(s.fs)
                fs = double(s.fs(1));
            end
            source_label = [fname, ext];

        otherwise
            warning('unsupported file format %s, using synthetic ecg', ext);
    end
end

% synthesize clean 360 hz ecg if no file was found
if isempty(raw_sig)
    raw_sig = generate_synthetic_ecg(n_target, fs);
end

% trim to requested segment length
n_samples = min(length(raw_sig), n_target);
ecg_clean = double(raw_sig(1:n_samples));

% normalize clean ecg to zero mean and unit variance
mu = sum(ecg_clean) / n_samples;
sigma = sqrt(sum((ecg_clean - mu) .^ 2) / max(n_samples - 1, 1));
if sigma > eps
    ecg_clean = (ecg_clean - mu) / sigma;
else
    ecg_clean = ecg_clean - mu;
end

% create time axis in seconds
t = (0:(n_samples - 1)) / fs;

% add reproducible test noise: baseline (<0.5 hz), 50 hz, and emg
rng(42);
baseline = 0.30 * sin(2 * pi * 0.3 * t);
powerline = 0.20 * sin(2 * pi * 50 * t);
emg = 0.15 * randn(1, n_samples);

ecg_noisy = ecg_clean + baseline + powerline + emg;

% return noise components for diagnostics
noise_info.source = source_label;
noise_info.baseline = baseline;
noise_info.powerline = powerline;
noise_info.emg = emg;
end

function sig = read_mitbih_212(file_path, max_samples)
% decode mit-bih format 212 binary file (two 12-bit samples per 3 bytes)
fid = fopen(file_path, 'rb');
if fid == -1
    error('cannot open ecg file: %s', file_path);
end
raw = fread(fid, inf, 'uint8');
fclose(fid);

n_triplets = floor(length(raw) / 3);
if nargin >= 2 && ~isempty(max_samples)
    n_triplets = min(n_triplets, ceil(max_samples / 2));
end

sig = zeros(1, n_triplets * 2);
for k = 1:n_triplets
    b1 = raw(3 * k - 2);
    b2 = raw(3 * k - 1);
    b3 = raw(3 * k);

    s1 = b1 + bitand(b2, 15) * 256;
    s2 = b3 + floor(b2 / 16) * 256;

    % convert 12-bit unsigned values to signed integers
    if s1 >= 2048
        s1 = s1 - 4096;
    end
    if s2 >= 2048
        s2 = s2 - 4096;
    end

    sig(2 * k - 1) = s1;
    sig(2 * k) = s2;
end
end

function ecg = generate_synthetic_ecg(n_samples, fs)
% synthesize clean pqrst ecg waveform at 360 hz (about 72 bpm)
t = (0:(n_samples - 1)) / fs;
ecg = zeros(1, n_samples);

% pqrst wave templates: [offset_sec, amplitude, width_sec]
waves = [ ...
    -0.160,  0.14, 0.022; ...
    -0.036, -0.15, 0.009; ...
     0.000,  1.20, 0.011; ...
     0.036, -0.25, 0.010; ...
     0.220,  0.30, 0.042  ...
];

% place heartbeats with small natural rhythm variation
beat_time = 0.45;
beat_idx = 0;
while beat_time < t(end) + 0.3
    for w = 1:size(waves, 1)
        center = beat_time + waves(w, 1);
        amp = waves(w, 2);
        width = waves(w, 3);
        ecg = ecg + amp * exp(-0.5 * ((t - center) / width) .^ 2);
    end
    beat_idx = beat_idx + 1;
    rr_interval = 0.83 + 0.015 * sin(0.7 * beat_idx);
    beat_time = beat_time + rr_interval;
end
end
