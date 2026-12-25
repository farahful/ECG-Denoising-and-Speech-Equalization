function y = sample_rate_conversion(x, fs_in, fs_out)
% Change the sample rate by the ratio L/M (L = up factor, M = down factor).
% Steps: 1) insert zeros (upsample)  2) low-pass filter  3) keep every M-th sample.
% The low-pass removes the images(resulted from upsample) (interpolation) and the frequencies above
% the new Nyquist limit (anti-aliasing) before decimation.
x = x(:);
g = fs_in;  r = fs_out;                    % gcd(greatest common divisor) by Euclid's algorithm
while r ~= 0, t = mod(g, r); g = r; r = t; end
L = fs_out / g;
M = fs_in / g;

% 1) upsample by L
xu = zeros(L * length(x), 1);
xu(1:L:end) = x;   % Insert L-1 zeros between samples.

% 2) windowed-sinc low-pass, cutoff = 0.5/max(L,M) of the upsampled rate
half = 10 * max(L, M);
n  = (-half:half).';
fc = 0.5 / max(L, M);
h  = 2*fc * ones(size(n));% Initialize the filter coefficients.
h(n ~= 0) = sin(2*pi*fc*n(n ~= 0)) ./ (pi*n(n ~= 0));   % ideal sinc low-pass filter
h  = h .* (0.54 + 0.46*cos(pi*n/half));                  % Hamming window (for reducing ripples )
h  = h / sum(h) * L;                                     %normalize the filter and restore the signal amplitude.
yf = zeros(length(xu) + length(h) - 1, 1);               %% Allocate memory for the filtered signal(for convolution)
for k = 1:length(h)
    yf(k : k + length(xu) - 1) = yf(k : k + length(xu) - 1) + h(k) * xu;% apply conv.
end
yf = yf(half + 1 : half + length(xu));                   % remove filter delay

% 3) downsample by M
y = yf(1:M:end);
end
