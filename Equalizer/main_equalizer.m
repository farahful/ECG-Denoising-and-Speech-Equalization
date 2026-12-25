% Main script: interactive multi-band speech equalizer.
clear; clc; close all;
addpath(genpath('..'));

% ---- input ----
name = input('Audio file name: ', 's');
[x, fs] = audioread(name);                 
x = x(:, 1);                         % use only one audio channel(mono)
 
% ---- bands ----
if input('Bands: 1 = preset, 2 = custom: ') == 2
    bands = input('Enter bands as [low high; low high; ...] in Hz: ');
    [ok, msg] = custom_bands(bands, fs); % Check if bands are valid.
    if ~ok, error(msg); end  %stop if invalid
else  
    bands = preset_bands(); %load preset band
end
gains = zeros(1, size(bands, 1));
for k = 1:size(bands, 1)
    gains(k) = input(sprintf('Gain of %d-%d Hz (dB): ', bands(k,1), bands(k,2)));
end

% ---- filter ----
families = {'fir', 'butter', 'cheby1', 'cheby2'};
family = families{input('Filter: 1 = FIR, 2 = Butterworth, 3 = Chebyshev I, 4 = Chebyshev II: ')};%select filter type
window = 'hamming'; % default FIR window
if strcmp(family, 'fir') % Check if the selected filter is FIR.
    windows = {'hamming', 'hann', 'blackman'};
    window = windows{input('Window: 1 = Hamming, 2 = Hann, 3 = Blackman: ')};
end
order = input('Filter order: ');
fs_out = input('Output sample rate (Hz): ');

% ---- process ----
y = equalize_audio(x, fs, bands, gains, family, order, window); %apply equalizer

% ---- spectrum before / after ----
[X, f]  = compute_fft(x(1:2^16), fs);% FFT original
[Y, ~]  = compute_fft(y(1:2^16), fs);% FFT of equalized
h = length(f) / 2; %half spectrum
figure; plot(f(1:h), 20*log10(abs(X(1:h)) + eps)); hold on;%plot original spectrum
plot(f(1:h), 20*log10(abs(Y(1:h)) + eps));%plot equalized spectrum
legend('Original', 'Equalized'); xlabel('Hz'); ylabel('dB'); title('Spectrum');

% ---- PSD and spectrogram ----
[Px, fp] = compute_psd(x, fs);  Py = compute_psd(y, fs);%psd for original,equalized
figure; plot(fp, 10*log10(Px + eps)); hold on; plot(fp, 10*log10(Py + eps));%plot original,equalized
legend('Original', 'Equalized'); xlabel('Hz'); ylabel('dB/Hz'); title('Welch PSD');
figure; compute_stft(y, fs);%show spectrogram

% ---- sample rate conversion and saving ----
audiowrite('equalized.wav',   sample_rate_conversion(y, fs, fs_out), fs_out);% Save converted audio.
audiowrite('equalized_4x.wav',   sample_rate_conversion(y, fs, 4*fs), 4*fs); % Save 4× sample rate.
audiowrite('equalized_half.wav', sample_rate_conversion(y, fs, fs/2), fs/2); % Save half sample rate.
sound(y, fs);% Play equalized audio.
