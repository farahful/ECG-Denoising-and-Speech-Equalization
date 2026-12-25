function w = generate_window(n_len, win_type)
% generate window vector from analytical formula
% inputs: n_len (number of samples), win_type ('hamming', 'hann', 'blackman')
% output: w (1 x n_len row vector)

if nargin < 2 || isempty(win_type)
    win_type = 'hamming';
end

if n_len < 1
    error('window length must be at least 1');
end

% return scalar 1 for single-sample window
if n_len == 1
    w = 1;
    return;
end

n = 0:(n_len - 1);
m = n_len - 1;
kind = lower(strtrim(win_type));

switch kind
    case 'hamming'
        % hamming window formula
        w = 0.54 - 0.46 * cos(2 * pi * n / m);
    case {'hann', 'hanning'}
        % hann (hanning) window formula
        w = 0.50 - 0.50 * cos(2 * pi * n / m);
    case 'blackman'
        % blackman window formula
        w = 0.42 - 0.50 * cos(2 * pi * n / m) + 0.08 * cos(4 * pi * n / m);
    case {'rect', 'rectangular'}
        % rectangular window
        w = ones(1, n_len);
    otherwise
        error('unsupported window type: %s', win_type);
end
end
