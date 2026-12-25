function [ecg_out, stages, coeffs] = denoise_ecg(ecg_in, fs, method, opts)
% apply high-pass, 50 hz notch, and low-pass stages to denoise ecg signal
% supports fir, butterworth, chebyshev type i, and chebyshev type ii designs
% inputs:
%   ecg_in - noisy input ecg vector
%   fs     - sampling frequency in hz (360 hz)
%   method - 'fir' (default), 'butter', 'cheby1', or 'cheby2'
%   opts   - optional struct with filter specifications
% outputs:
%   ecg_out - final denoised ecg vector
%   stages  - struct with after_hp, after_notch, and after_lp signals
%   coeffs  - struct with b, a, z, and p for all three stages

if nargin < 3 || isempty(method)
    method = 'fir';
end
if nargin < 4 || isempty(opts)
    opts = struct();
end

% set agreed default ecg filter specifications
opts = set_default(opts, 'f_hp', 0.5);
opts = set_default(opts, 'f_hp_stop', 0.1);
opts = set_default(opts, 'f_notch', [49, 51]);
opts = set_default(opts, 'f_lp', 100);
opts = set_default(opts, 'f_lp_stop', 130);
opts = set_default(opts, 'win_type', 'hamming');
opts = set_default(opts, 'order_hp', 900);
opts = set_default(opts, 'order_notch', 360);
opts = set_default(opts, 'order_lp', 72);
opts = set_default(opts, 'iir_order_hp', 2);
opts = set_default(opts, 'iir_order_notch', 2);
opts = set_default(opts, 'iir_order_lp', 6);
opts = set_default(opts, 'rp', 1);
opts = set_default(opts, 'rs', 40);
opts = set_default(opts, 'zero_phase', true);

kind = lower(strtrim(method));
z_hp = []; p_hp = [];
z_notch = []; p_notch = [];
z_lp = []; p_lp = [];

% design high-pass, 50 hz notch, and low-pass stages
switch kind
    case 'fir'
        [b_hp, a_hp] = design_fir('high', opts.order_hp, opts.f_hp, fs, opts.win_type);
        [b_notch, a_notch] = design_fir('bandstop', opts.order_notch, opts.f_notch, fs, opts.win_type);
        [b_lp, a_lp] = design_fir('low', opts.order_lp, opts.f_lp, fs, opts.win_type);

    case {'butter', 'butterworth'}
        [b_hp, a_hp, z_hp, p_hp] = design_butterworth(opts.iir_order_hp, opts.f_hp, fs, 'high');
        [b_notch, a_notch, z_notch, p_notch] = design_butterworth(opts.iir_order_notch, opts.f_notch, fs, 'stop');
        [b_lp, a_lp, z_lp, p_lp] = design_butterworth(opts.iir_order_lp, opts.f_lp, fs, 'low');

    case {'cheby1', 'chebyshev1'}
        % halve ripple in zero-phase mode since forward-backward pass doubles db ripple
        rp_use = opts.rp;
        if opts.zero_phase
            rp_use = opts.rp / 2;
        end
        [b_hp, a_hp, z_hp, p_hp] = design_chebyshev1(opts.iir_order_hp, rp_use, opts.f_hp, fs, 'high');
        [b_notch, a_notch, z_notch, p_notch] = design_chebyshev1(opts.iir_order_notch, rp_use, opts.f_notch, fs, 'stop');
        [b_lp, a_lp, z_lp, p_lp] = design_chebyshev1(opts.iir_order_lp, rp_use, opts.f_lp, fs, 'low');

    case {'cheby2', 'chebyshev2'}
        % chebyshev ii uses stopband edges (f_hp_stop, f_notch, f_lp_stop)
        [b_hp, a_hp, z_hp, p_hp] = design_chebyshev2(opts.iir_order_hp, opts.rs, opts.f_hp_stop, fs, 'high');
        [b_notch, a_notch, z_notch, p_notch] = design_chebyshev2(opts.iir_order_notch, opts.rs, opts.f_notch, fs, 'stop');
        [b_lp, a_lp, z_lp, p_lp] = design_chebyshev2(opts.iir_order_lp, opts.rs, opts.f_lp_stop, fs, 'low');

    otherwise
        error('unsupported denoising method: %s', method);
end

% stage 1: high-pass filter to remove baseline wander (< 0.5 hz)
after_hp = apply_filter(b_hp, a_hp, ecg_in, opts.zero_phase);

% stage 2: 50 hz notch filter to remove power-line interference
after_notch = apply_filter(b_notch, a_notch, after_hp, opts.zero_phase);

% stage 3: low-pass filter to reduce high-frequency emg noise (> 100 hz)
after_lp = apply_filter(b_lp, a_lp, after_notch, opts.zero_phase);

ecg_out = after_lp;

% store intermediate signals for step-by-step plotting
stages.after_hp = after_hp;
stages.after_notch = after_notch;
stages.after_lp = after_lp;

% store filter coefficients and poles/zeros for shared analysis routines
coeffs.method = kind;
coeffs.win_type = opts.win_type;
coeffs.zero_phase = opts.zero_phase;
coeffs.b_hp = b_hp;
coeffs.a_hp = a_hp;
coeffs.z_hp = z_hp;
coeffs.p_hp = p_hp;
coeffs.b_notch = b_notch;
coeffs.a_notch = a_notch;
coeffs.z_notch = z_notch;
coeffs.p_notch = p_notch;
coeffs.b_lp = b_lp;
coeffs.a_lp = a_lp;
coeffs.z_lp = z_lp;
coeffs.p_lp = p_lp;
end

function s = set_default(s, field_name, val)
% assign default field value if missing or empty
if ~isfield(s, field_name) || isempty(s.(field_name))
    s.(field_name) = val;
end
end
