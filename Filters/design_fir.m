function [b, a] = design_fir(filter_type, order, fc, fs, win_type)
% design window-based linear-phase fir filter from ideal impulse response
% inputs:
%   filter_type - 'low', 'high', 'bandpass', or 'bandstop'
%   order       - filter order (defaults to 64 if empty)
%   fc          - cutoff frequency in hz (scalar or [f1 f2])
%   fs          - sampling frequency in hz
%   win_type    - 'hamming' (default), 'hann', or 'blackman'
% outputs:
%   b - fir numerator coefficients (1 x (order+1))
%   a - denominator scalar (1)

if nargin < 2 || isempty(order)
    order = 64;
end
if nargin < 5 || isempty(win_type)
    win_type = 'hamming';
end

kind = lower(strtrim(filter_type));
fn = fs / 2;

% enforce even order for high-pass and band-stop (type i linear phase)
if any(strcmp(kind, {'high', 'highpass', 'bandstop', 'stop', 'notch'}))
    if mod(order, 2) ~= 0
        order = order + 1;
    end
end

n_len = order + 1;
n = 0:order;
mid = order / 2;
k = n - mid;

% centered unit impulse
delta = double(k == 0);

switch kind
    case {'low', 'lowpass'}
        f_cut = clamp_cutoff(fc(1), fn);
        wc = 2 * pi * f_cut / fs;
        h_ideal = ideal_lowpass(wc, k);

    case {'high', 'highpass'}
        f_cut = clamp_cutoff(fc(1), fn);
        wc = 2 * pi * f_cut / fs;
        h_ideal = delta - ideal_lowpass(wc, k);

    case {'bandpass', 'band'}
        f1 = clamp_cutoff(fc(1), fn);
        f2 = clamp_cutoff(fc(2), fn);
        if f1 >= f2
            error('lower cutoff must be smaller than upper cutoff');
        end
        w1 = 2 * pi * f1 / fs;
        w2 = 2 * pi * f2 / fs;
        h_ideal = ideal_lowpass(w2, k) - ideal_lowpass(w1, k);

    case {'bandstop', 'stop', 'notch'}
        f1 = clamp_cutoff(fc(1), fn);
        f2 = clamp_cutoff(fc(2), fn);
        if f1 >= f2
            error('lower cutoff must be smaller than upper cutoff');
        end
        w1 = 2 * pi * f1 / fs;
        w2 = 2 * pi * f2 / fs;
        h_ideal = delta - (ideal_lowpass(w2, k) - ideal_lowpass(w1, k));

    otherwise
        error('unsupported filter type: %s', filter_type);
end

% multiply ideal impulse response by chosen window
w = generate_window(n_len, win_type);
b = h_ideal .* w;

% normalize passband gain to unity (0 db)
switch kind
    case {'low', 'lowpass', 'bandstop', 'stop', 'notch'}
        % normalize at dc
        gain = sum(b);
    case {'high', 'highpass'}
        % normalize at nyquist frequency
        gain = sum(b .* ((-1) .^ n));
    case {'bandpass', 'band'}
        % normalize at band center frequency
        w0 = pi * (f1 + f2) / fs;
        gain = abs(sum(b .* exp(-1j * w0 * n)));
end

if abs(gain) > eps
    b = b / gain;
end

a = 1;
end

function h = ideal_lowpass(wc, k)
% ideal low-pass impulse response sin(wc*k)/(pi*k)
h = zeros(size(k));
z_idx = (k == 0);
nz_idx = ~z_idx;
h(z_idx) = wc / pi;
h(nz_idx) = sin(wc * k(nz_idx)) ./ (pi * k(nz_idx));
end

function f_out = clamp_cutoff(f_in, fn)
% validate cutoff frequency against nyquist limit
if f_in <= 0
    error('cutoff frequency (%.2f hz) must be positive', f_in);
end
if f_in >= fn
    % keep edge strictly below nyquist if equal to limit
    if abs(f_in - fn) < 1e-6
        f_out = 0.999 * fn;
    else
        error('cutoff frequency (%.2f hz) exceeds nyquist (%.2f hz)', f_in, fn);
    end
else
    f_out = f_in;
end
end
