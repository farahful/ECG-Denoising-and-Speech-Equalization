function y = apply_filter(b, a, x, zero_phase)
% apply fir or iir filter using the direct difference equation
% inputs:
%   b          - numerator coefficients
%   a          - denominator coefficients (1 for fir)
%   x          - input signal vector (row or column)
%   zero_phase - optional logical flag for forward-backward pass (default false)
% output:
%   y - filtered signal with same orientation as x

if nargin < 4 || isempty(zero_phase)
    zero_phase = false;
end

% preserve original orientation and compute on row vectors
is_col = iscolumn(x);
x_row = double(x(:).');
b_row = double(b(:).');
a_row = double(a(:).');

if isempty(a_row) || a_row(1) == 0
    error('first denominator coefficient a(1) cannot be zero');
end

% normalize coefficients so a(1) equals 1
if a_row(1) ~= 1
    b_row = b_row / a_row(1);
    a_row = a_row / a_row(1);
end

if ~zero_phase
    % causal single-pass difference equation filtering
    y_row = filter_causal(b_row, a_row, x_row);
else
    % zero-phase forward-backward filtering with reflected edge padding
    n_len = length(x_row);
    pad = min(3 * max(length(b_row), length(a_row)), n_len - 1);

    if pad > 0
        left_pad = 2 * x_row(1) - x_row(pad + 1:-1:2);
        right_pad = 2 * x_row(end) - x_row(end - 1:-1:end - pad);
        x_pad = [left_pad, x_row, right_pad];
    else
        x_pad = x_row;
    end

    % forward pass then reversed backward pass
    y_fwd = filter_causal(b_row, a_row, x_pad);
    y_rev = filter_causal(b_row, a_row, y_fwd(end:-1:1));
    y_full = y_rev(end:-1:1);

    % strip padding to restore original length
    y_row = y_full(pad + 1 : pad + n_len);
end

% restore original vector orientation
if is_col
    y = y_row.';
else
    y = y_row;
end
end

function y = filter_causal(b, a, x)
% evaluate causal difference equation:
% y[n] = sum(b[k]*x[n-k]) - sum(a[j]*y[n-j])
n_len = length(x);
nb = length(b);
na = length(a);

% feedforward fir sum
v = zeros(1, n_len);
k_limit = min(nb, n_len);
for k = 1:k_limit
    v(k:n_len) = v(k:n_len) + b(k) * x(1:n_len - k + 1);
end

% pure fir case finishes immediately
if na == 1
    y = v;
    return;
end

% recursive iir feedback loop
y = zeros(1, n_len);
a_fb = a(2:na);
for n = 1:n_len
    acc = v(n);
    j_max = min(na - 1, n - 1);
    if j_max > 0
        acc = acc - a_fb(1:j_max) * y(n - 1:-1:n - j_max).';
    end
    y(n) = acc;
end
end
