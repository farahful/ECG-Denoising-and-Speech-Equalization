function [X, f] = compute_fft(x, fs, N)
% Radix-2 FFT (decimation in time). N must be a power of 2 (default: next power of 2).
% X = N-point DFT, f = frequency axis in Hz.
x = x(:);%convert to column
if nargin < 3, N = 2^ceil(log2(length(x))); end %if user didn't enter N, nargin is num. of inputs
if length(x) < N 
    x = [x; zeros(N-length(x),1)];
else
    x = x(1:N);
end                % zero-pad if signal<N else cut to N
stages = log2(N);

% 1) reorder the samples in bit-reversed order
idx = (0:N-1).';  rev = zeros(N, 1);
for b = 1:stages
    rev = 2*rev + mod(idx, 2);
    idx = floor(idx / 2);
end 
X = x(rev + 1); %matlab start from 1 not 0

% 2) butterfly stages: combine blocks of size m/2 into blocks of size m
for s = 1:stages
    m = 2^s;  half = m / 2;
    W = exp(-2i*pi*(0:half-1).' / m);                % twiddle factors rule
    X = reshape(X, m, []);                           % each column = one block
    top = X(1:half, :);                              %first 1/2 of each block
    bottom = W .* X(half+1:m, :);                     %second 1/2 * twiddle factor
    X = [top + bottom; top - bottom];                 % output1=top + bottom , output2=top - bottom
end
X = X(:); %make it vector
f = (0:N-1).' * fs / N;
end
