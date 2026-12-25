function [snr_in, snr_out, snr_imp, delay_samples] = calculate_snr(ecg_clean, ecg_noisy, ecg_denoised, max_lag, edge_trim)
% compute input snr, output snr, and improvement with a clean reference
% aligns filter group delay using cross-correlation and trims edge transients
% inputs:
%   ecg_clean    - clean reference ecg vector
%   ecg_noisy    - noisy input ecg vector
%   ecg_denoised - filtered output ecg vector
%   max_lag      - maximum delay search in samples (optional)
%   edge_trim    - samples trimmed from both ends (optional)
% outputs:
%   snr_in        - input snr in db
%   snr_out       - output snr in db after delay alignment
%   snr_imp       - snr improvement in db (snr_out - snr_in)
%   delay_samples - estimated filter delay in samples

x_clean = double(ecg_clean(:).');
x_noisy = double(ecg_noisy(:).');
x_out = double(ecg_denoised(:).');

n_len = min([length(x_clean), length(x_noisy), length(x_out)]);
x_clean = x_clean(1:n_len);
x_noisy = x_noisy(1:n_len);
x_out = x_out(1:n_len);

if nargin < 4 || isempty(max_lag)
    max_lag = min(1000, floor(n_len / 4));
end
if nargin < 5 || isempty(edge_trim)
    edge_trim = min(round(0.05 * n_len), 360);
end

% estimate group delay using xcorr (covered in lab 0)
[c_vals, lags] = xcorr(x_out, x_clean, max_lag, 'coeff');
[~, best_idx] = max(c_vals);
delay_samples = lags(best_idx);

% shift denoised signal to align peaks with clean reference
if delay_samples >= 0
    c_al = x_clean(1 : n_len - delay_samples);
    n_al = x_noisy(1 : n_len - delay_samples);
    o_al = x_out(1 + delay_samples : n_len);
else
    shift = -delay_samples;
    c_al = x_clean(1 + shift : n_len);
    n_al = x_noisy(1 + shift : n_len);
    o_al = x_out(1 : n_len - shift);
end

% trim boundary samples to exclude filter startup transients
m_len = length(c_al);
trim = min(edge_trim, floor((m_len - 10) / 2));
if trim > 0
    c_use = c_al(trim + 1 : m_len - trim);
    n_use = n_al(trim + 1 : m_len - trim);
    o_use = o_al(trim + 1 : m_len - trim);
else
    c_use = c_al;
    n_use = n_al;
    o_use = o_al;
end

% compute signal power and noise powers
p_sig = sum(c_use .^ 2);
p_noise_in = sum((n_use - c_use) .^ 2) + eps;
p_noise_out = sum((o_use - c_use) .^ 2) + eps;

% compute snr values in db
snr_in = 10 * log10(p_sig / p_noise_in);
snr_out = 10 * log10(p_sig / p_noise_out);
snr_imp = snr_out - snr_in;
end
