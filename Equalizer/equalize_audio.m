function y = equalize_audio(x, fs, bands, gains_dB, family, order, window) % y is audio after edit 
% Equalizer: filter every band, multiply by its gain, then add all bands.
%   family: 'fir' | 'butter' | 'cheby1' | 'cheby2' (type of filter)    window: 'hamming'|'hann'|'blackman'
% Uses the teammates' functions (b,a convention):
%   design_fir(type,order,fc,fs,window), design_butterworth(order,fc,fs,type),
%   design_chebyshev1(order,Rp,fc,fs,type), design_chebyshev2(order,Rs,fc,fs,type),
%   apply_filter(b,a,x)
x = x(:);% original sound
y = zeros(size(x));
for k = 1:size(bands, 1)
    lo = bands(k,1); %band start
    hi = bands(k,2);%band end

    % choose filter type from the band edges
    if lo == 0,            type = 'low';       fc = hi;
    elseif hi >= fs/2,     type = 'high';      fc = lo;
    else                   type = 'bandpass';  fc = [lo hi];
    end

    % design the filter (a = 1 for FIR)
    switch family
        case 'fir',    b = design_fir(type, order, fc, fs, window);  a = 1;% a is denominator
        case 'butter', [b, a] = design_butterworth(order, fc, fs, type);   % b is numerator
        case 'cheby1', [b, a] = design_chebyshev1(order, 1, fc, fs, type);    % 1 dB ripple
        case 'cheby2', [b, a] = design_chebyshev2(order, 40, fc, fs, type);   % 40 dB stop band attenuation
    end

    gain = 10^(gains_dB(k) / 20);          %rule to convert  dB -> linear
    y = y + gain * apply_filter(b, a, x);  %% Filter current band → apply gain → add to final output

    % plot the analysis of each band (Teammate 2)
    num  = '010203040506070809101112';
    name = [family ' - Band ' num(2*k-1:2*k)];   % for example: butter - Band 03
    frequency_response(b, a, fs, name);
    impulse_response(b, a, 1000, name);
    step_response(b, a, 1000, name);
    pole_zero_analysis(b, a, [], [], name);   % empty z,p: check the real b,a
end

% avoid clipping
peak = max(abs(y));% largest +ve value
if peak > 1, y = y / peak; end % Normalize output to avoid clipping (keep max amplitude ≤ 1)
end
