function [P, f] = compute_psd(x, fs, winlen, overlap)
% Welch PSD: overlapping Hann-windowed segments, averaged periodograms.
% P = one-sided PSD (power/Hz), f = frequencies 0..fs/2 (Hz).
x = x(:);
if nargin < 3, winlen = 1024; end                    % segment length (power of 2)
if nargin < 4, overlap = 0.5; end                    % 50% overlap
n = (0:winlen-1).';
w = 0.5 - 0.5*cos(2*pi*n / winlen);                  % Hann window
step = round(winlen * (1 - overlap));
count = floor((length(x) - winlen) / step) + 1;      % number of segments

P = zeros(winlen, 1);
for k = 1:count
    seg = x((k-1)*step + (1:winlen)) .* w;
    X = compute_fft(seg, fs, winlen);
    P = P + abs(X).^2;                               % periodogram
end
P = P / (count * sum(w.^2) * fs);                    % average and scale
P = P(1:winlen/2 + 1);
P(2:end-1) = 2 * P(2:end-1);                         % one-sided
f = (0:winlen/2).' * fs / winlen;
end
