function [S, f, t] = compute_stft(x, fs, winlen, hop)
% Short-time Fourier transform: framed, Hann-windowed FFT.
% With no output arguments it plots the spectrogram.
x = x(:);
if nargin < 3, winlen = 1024; end                    % frame length (power of 2)
if nargin < 4, hop = winlen / 2; end
n = (0:winlen-1).';
w = 0.5 - 0.5*cos(2*pi*n / winlen);                  % Hann window
frames = floor((length(x) - winlen) / hop) + 1;      % Number of frames that fit in the signal

S = zeros(winlen/2 + 1, frames);                     % Initialize STFT matrix (rows = frequencies, columns = frames)
for k = 1:frames
    seg = x((k-1)*hop + (1:winlen)) .* w;            % Extract current frame and apply Hann window
    X = compute_fft(seg, fs, winlen);
    S(:, k) = X(1:winlen/2 + 1);                     % Store positive-frequency spectrum for this frame
end
f = (0:winlen/2).' * fs / winlen;
t = ((0:frames-1) * hop + winlen/2) / fs;            % Time corresponding to the center of each frame

if nargout == 0 % number of outputs
    imagesc(t, f, 20*log10(abs(S) + eps)); % Plot STFT magnitude as a spectrogram
    axis xy; colorbar
    xlabel('Time (s)'); ylabel('Frequency (Hz)'); title('Spectrogram (dB)');
end
end
