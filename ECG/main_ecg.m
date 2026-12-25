% dsp final project - part i: ecg signal denoising
% loads ecg data, compares fir and iir filters, computes snr, and plots results

clear; clc; close all;

% add project folders relative to this script
ecg_dir = fileparts(mfilename('fullpath'));
root_dir = fullfile(ecg_dir, '..');
addpath(fullfile(root_dir, 'Filters'));
addpath(fullfile(root_dir, 'Analysis'));

% section 1: ecg characteristics and filter specifications
fs_target = 360;
duration_sec = 10;

spec.f_hp = 0.5;
spec.f_hp_stop = 0.1;
spec.f_notch = [49, 51];
spec.f_lp = 100;
spec.f_lp_stop = 130;
spec.rp = 1;
spec.rs = 40;
spec.order_hp = 900;
spec.order_notch = 360;
spec.order_lp = 72;
spec.iir_order_hp = 2;
spec.iir_order_notch = 2;
spec.iir_order_lp = 6;
spec.zero_phase = true;

fprintf('=====================================================\n');
fprintf('  part i: ecg signal denoising\n');
fprintf('=====================================================\n');
fprintf('sampling frequency : %d hz | useful band: 0.5 - 100 hz\n', fs_target);
fprintf('hp spec    : pass=%.1f hz, stop=%.1f hz, rp=%d db, rs=%d db\n', ...
    spec.f_hp, spec.f_hp_stop, spec.rp, spec.rs);
fprintf('notch spec : stopband=%.0f-%.0f hz (50 hz center, bw=2 hz)\n', ...
    spec.f_notch(1), spec.f_notch(2));
fprintf('lp spec    : pass=%d hz, stop=%d hz, rp=%d db, rs=%d db\n\n', ...
    spec.f_lp, spec.f_lp_stop, spec.rp, spec.rs);

% section 2: load clean reference and noisy ecg signal
[ecg_clean, ecg_noisy, t, fs, noise_info] = load_ecg('', duration_sec, fs_target);
fprintf('ecg source : %s (%d samples, %.1f s at %d hz)\n\n', ...
    noise_info.source, length(ecg_clean), t(end), fs);

% section 3: run fir and iir denoising configurations
opts_ham = spec; opts_ham.win_type = 'hamming';
[ecg_ham, stages_ham, coeffs_ham] = denoise_ecg(ecg_noisy, fs, 'fir', opts_ham);

opts_hann = spec; opts_hann.win_type = 'hann';
[ecg_hann, ~, ~] = denoise_ecg(ecg_noisy, fs, 'fir', opts_hann);

opts_blk = spec; opts_blk.win_type = 'blackman';
[ecg_blk, ~, ~] = denoise_ecg(ecg_noisy, fs, 'fir', opts_blk);

% causal fir pass to check linear-phase delay alignment
opts_causal = spec; opts_causal.win_type = 'hamming'; opts_causal.zero_phase = false;
[ecg_causal, ~, ~] = denoise_ecg(ecg_noisy, fs, 'fir', opts_causal);

% iir designs using shared butterworth and chebyshev i/ii modules
[ecg_bw, ~, coeffs_bw] = denoise_ecg(ecg_noisy, fs, 'butter', spec);
% use odd orders for chebyshev i so passband gain starts at 0 db
opts_c1 = spec; opts_c1.iir_order_hp = 3; opts_c1.iir_order_notch = 3; opts_c1.iir_order_lp = 5;
[ecg_c1, ~, coeffs_c1] = denoise_ecg(ecg_noisy, fs, 'cheby1', opts_c1);
[ecg_c2, ~, coeffs_c2] = denoise_ecg(ecg_noisy, fs, 'cheby2', spec);

names = { ...
    'fir hamming (zero-phase)', ...
    'fir hann (zero-phase)', ...
    'fir blackman (zero-phase)', ...
    'fir hamming (causal)', ...
    'iir butterworth', ...
    'iir chebyshev i', ...
    'iir chebyshev ii' ...
};
signals = {ecg_ham, ecg_hann, ecg_blk, ecg_causal, ecg_bw, ecg_c1, ecg_c2};

% section 4: snr validation table (delay-aligned and transient-trimmed)
fprintf('--- snr validation results ---\n');
fprintf('%-26s | %8s | %8s | %8s | %6s\n', ...
    'configuration', 'snr_in', 'snr_out', 'improv', 'delay');
fprintf('----------------------------------------------------------------------\n');

for idx = 1:length(names)
    [snr_in, snr_out, snr_imp, d_samp] = calculate_snr(ecg_clean, ecg_noisy, signals{idx});
    fprintf('%-26s | %6.2f db | %6.2f db | %+6.2f db | %4d\n', ...
        names{idx}, snr_in, snr_out, snr_imp, d_samp);
end

% print brief filter coefficient summary
fprintf('\n--- filter coefficient summary ---\n');
fprintf('fir hamming hp    (order %d): ', length(coeffs_ham.b_hp) - 1);
fprintf('%.6f ', coeffs_ham.b_hp(1:5)); fprintf('...\n');
fprintf('fir hamming notch (order %d): ', length(coeffs_ham.b_notch) - 1);
fprintf('%.6f ', coeffs_ham.b_notch(1:5)); fprintf('...\n');
fprintf('fir hamming lp    (order %d): ', length(coeffs_ham.b_lp) - 1);
fprintf('%.6f ', coeffs_ham.b_lp(1:5)); fprintf('...\n');
fprintf('butterworth hp    (order %d) | notch (order %d) | lp (order %d)\n', ...
    length(coeffs_bw.a_hp) - 1, length(coeffs_bw.a_notch) - 1, length(coeffs_bw.a_lp) - 1);
fprintf('chebyshev i hp    (order %d) | notch (order %d) | lp (order %d)\n', ...
    length(coeffs_c1.a_hp) - 1, length(coeffs_c1.a_notch) - 1, length(coeffs_c1.a_lp) - 1);
fprintf('chebyshev ii hp   (order %d) | notch (order %d) | lp (order %d)\n', ...
    length(coeffs_c2.a_hp) - 1, length(coeffs_c2.a_notch) - 1, length(coeffs_c2.a_lp) - 1);

% section 5: time-domain comparison plots
% figure 1: stage-by-stage ecg denoising
figure('Name', 'ecg denoising stages', 'NumberTitle', 'off');
subplot(5, 1, 1);
plot(t, ecg_clean, 'b', 'LineWidth', 1.0);
title('clean reference ecg'); ylabel('amp'); grid on; xlim([0 t(end)]);

subplot(5, 1, 2);
plot(t, ecg_noisy, 'r', 'LineWidth', 0.8);
title('noisy ecg (baseline + 50 hz + emg)'); ylabel('amp'); grid on; xlim([0 t(end)]);

subplot(5, 1, 3);
plot(t, stages_ham.after_hp, 'Color', [0.2 0.5 0.8], 'LineWidth', 0.9);
title('stage 1: after high-pass (baseline removed)'); ylabel('amp'); grid on; xlim([0 t(end)]);

subplot(5, 1, 4);
plot(t, stages_ham.after_notch, 'Color', [0.6 0.2 0.7], 'LineWidth', 0.9);
title('stage 2: after 50 hz notch'); ylabel('amp'); grid on; xlim([0 t(end)]);

subplot(5, 1, 5);
plot(t, ecg_ham, 'g', 'LineWidth', 1.0);
title('stage 3: final fir denoised ecg'); ylabel('amp'); xlabel('time (s)'); grid on; xlim([0 t(end)]);

% figure 2: fir vs iir time-domain comparison
figure('Name', 'fir vs iir ecg comparison', 'NumberTitle', 'off');
subplot(5, 1, 1);
plot(t, ecg_clean, 'b', 'LineWidth', 1.0);
title('clean reference ecg'); ylabel('amp'); grid on; xlim([0 t(end)]);

subplot(5, 1, 2);
plot(t, ecg_noisy, 'r', 'LineWidth', 0.8);
title('noisy ecg'); ylabel('amp'); grid on; xlim([0 t(end)]);

subplot(5, 1, 3);
plot(t, ecg_ham, 'g', 'LineWidth', 1.0);
title('fir hamming denoised'); ylabel('amp'); grid on; xlim([0 t(end)]);

subplot(5, 1, 4);
plot(t, ecg_bw, 'm', 'LineWidth', 1.0);
title('iir butterworth denoised'); ylabel('amp'); grid on; xlim([0 t(end)]);

subplot(5, 1, 5);
plot(t, ecg_c1, 'Color', [0.85 0.45 0.1], 'LineWidth', 1.0);
title('iir chebyshev i denoised'); ylabel('amp'); xlabel('time (s)'); grid on; xlim([0 t(end)]);

% figure 3: zoomed waveform check for qrs morphology
z_idx = (t >= 2.0) & (t <= 4.0);
figure('Name', 'qrs morphology check', 'NumberTitle', 'off');
plot(t(z_idx), ecg_noisy(z_idx), 'Color', [0.85 0.65 0.65], 'LineWidth', 0.8); hold on;
plot(t(z_idx), ecg_clean(z_idx), 'b--', 'LineWidth', 1.3);
plot(t(z_idx), ecg_ham(z_idx), 'k', 'LineWidth', 1.1);
plot(t(z_idx), ecg_bw(z_idx), 'm:', 'LineWidth', 1.2);
title('zoomed ecg waveform (2-4 s)');
xlabel('time (s)'); ylabel('amplitude');
legend('noisy', 'clean reference', 'fir hamming', 'iir butterworth');
grid on;

% figure 4: window functions from generate_window.m
w_len = 73;
n_axis = 0:(w_len - 1);
figure('Name', 'fir window functions', 'NumberTitle', 'off');
plot(n_axis, generate_window(w_len, 'hamming'), 'b', 'LineWidth', 1.4); hold on;
plot(n_axis, generate_window(w_len, 'hann'), 'r--', 'LineWidth', 1.4);
plot(n_axis, generate_window(w_len, 'blackman'), 'g-.', 'LineWidth', 1.4);
title('window functions (n = 73)');
xlabel('sample n'); ylabel('amplitude');
legend('hamming', 'hann', 'blackman');
grid on;

% section 6: filter response analysis using shared analysis modules
frequency_response(coeffs_ham.b_lp, coeffs_ham.a_lp, fs, 'FIR Hamming LPF 100 Hz');
impulse_response(coeffs_ham.b_lp, coeffs_ham.a_lp, 100, 'FIR Hamming LPF 100 Hz');
step_response(coeffs_ham.b_lp, coeffs_ham.a_lp, 100, 'FIR Hamming LPF 100 Hz');
[~, ~, st_fir_lp] = pole_zero_analysis(coeffs_ham.b_lp, coeffs_ham.a_lp, [], [], 'FIR Hamming LPF 100 Hz');

frequency_response(coeffs_bw.b_hp, coeffs_bw.a_hp, fs, 'Butterworth HPF 0.5 Hz');
[~, ~, st_bw_hp] = pole_zero_analysis(coeffs_bw.b_hp, coeffs_bw.a_hp, coeffs_bw.z_hp, coeffs_bw.p_hp, 'Butterworth HPF 0.5 Hz');

frequency_response(coeffs_bw.b_notch, coeffs_bw.a_notch, fs, 'Butterworth Notch 50 Hz');
[~, ~, st_bw_nt] = pole_zero_analysis(coeffs_bw.b_notch, coeffs_bw.a_notch, coeffs_bw.z_notch, coeffs_bw.p_notch, 'Butterworth Notch 50 Hz');

frequency_response(coeffs_c1.b_lp, coeffs_c1.a_lp, fs, 'Chebyshev I LPF 100 Hz');
[~, ~, st_c1_lp] = pole_zero_analysis(coeffs_c1.b_lp, coeffs_c1.a_lp, coeffs_c1.z_lp, coeffs_c1.p_lp, 'Chebyshev I LPF 100 Hz');

fprintf('\n--- stability check (1 = stable) ---\n');
fprintf('fir lp: %d | butter hp: %d | butter notch: %d | cheby1 lp: %d\n', ...
    st_fir_lp, st_bw_hp, st_bw_nt, st_c1_lp);

% section 7: spectral analysis using shared psd and stft modules
[p_noisy, f_psd] = compute_psd(ecg_noisy, fs, 512, 0.5);
[p_clean, ~] = compute_psd(ecg_clean, fs, 512, 0.5);
[p_ham, ~] = compute_psd(ecg_ham, fs, 512, 0.5);
[p_bw, ~] = compute_psd(ecg_bw, fs, 512, 0.5);
[p_c1, ~] = compute_psd(ecg_c1, fs, 512, 0.5);
[p_c2, ~] = compute_psd(ecg_c2, fs, 512, 0.5);

figure('Name', 'welch psd comparison', 'NumberTitle', 'off');
plot(f_psd, 10 * log10(p_noisy + eps), 'r', 'LineWidth', 1.2); hold on;
plot(f_psd, 10 * log10(p_clean + eps), 'b--', 'LineWidth', 1.2);
plot(f_psd, 10 * log10(p_ham + eps), 'g', 'LineWidth', 1.1);
plot(f_psd, 10 * log10(p_bw + eps), 'm', 'LineWidth', 1.1);
plot(f_psd, 10 * log10(p_c1 + eps), 'Color', [0.85 0.45 0.1], 'LineWidth', 1.1);
plot(f_psd, 10 * log10(p_c2 + eps), 'c:', 'LineWidth', 1.1);
xlabel('frequency (hz)'); ylabel('psd (db/hz)');
title('power spectral density (welch method)');
legend('noisy', 'clean', 'fir hamming', 'butterworth', 'chebyshev i', 'chebyshev ii');
grid on; xlim([0 fs / 2]);

% before and after spectrograms using shared stft module
figure('Name', 'ecg spectrogram comparison', 'NumberTitle', 'off');
subplot(2, 2, 1);
compute_stft(ecg_noisy, fs, 128, 64);
title('noisy ecg');
subplot(2, 2, 2);
compute_stft(ecg_ham, fs, 128, 64);
title('fir hamming denoised');
subplot(2, 2, 3);
compute_stft(ecg_bw, fs, 128, 64);
title('iir butterworth denoised');
subplot(2, 2, 4);
compute_stft(ecg_c1, fs, 128, 64);
title('iir chebyshev i denoised');

% section 8: optional validation on record 106 when present in data/ecg
rec106_path = fullfile(root_dir, 'Data', 'ECG', '106.dat');
if exist(rec106_path, 'file') == 2
    fprintf('\n--- extra validation: record 106 ---\n');
    [e106_clean, e106_noisy, t106, fs106] = load_ecg(rec106_path, duration_sec, fs_target);
    [e106_fir, ~, ~] = denoise_ecg(e106_noisy, fs106, 'fir', opts_ham);
    [e106_bw, ~, ~] = denoise_ecg(e106_noisy, fs106, 'butter', spec);
    [s_in, s_fir, imp_fir, d_fir] = calculate_snr(e106_clean, e106_noisy, e106_fir);
    [~, s_bw, imp_bw, d_bw] = calculate_snr(e106_clean, e106_noisy, e106_bw);
    fprintf('record 106 fir        | snr_in=%.2f db | snr_out=%.2f db | improv=%+.2f db | delay=%d\n', ...
        s_in, s_fir, imp_fir, d_fir);
    fprintf('record 106 butterworth| snr_in=%.2f db | snr_out=%.2f db | improv=%+.2f db | delay=%d\n', ...
        s_in, s_bw, imp_bw, d_bw);

    figure('Name', 'record 106 denoising', 'NumberTitle', 'off');
    subplot(3, 1, 1); plot(t106, e106_noisy, 'r'); title('record 106 noisy'); ylabel('amp'); grid on;
    subplot(3, 1, 2); plot(t106, e106_fir, 'g'); title('record 106 fir denoised'); ylabel('amp'); grid on;
    subplot(3, 1, 3); plot(t106, e106_bw, 'm'); title('record 106 butterworth denoised'); ylabel('amp'); xlabel('time (s)'); grid on;
end

fprintf('\npart i ecg denoising complete.\n');
