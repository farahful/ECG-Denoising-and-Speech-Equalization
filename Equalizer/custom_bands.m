function [ok, msg] = custom_bands(bands, fs)% each band have range of freq
% Check custom bands (each row = [low high] in Hz).
% Rules: 4 to 12 bands, ordered, contiguous, from 0 to 20000 Hz, below Nyquist.
ok = false;% assume wrong data
n = size(bands, 1);%count num of columns only
if n < 4 || n > 12,                 msg = 'Use 4 to 12 bands.'; return; end
if bands(1,1) ~= 0 || bands(end,2) ~= 20000% bands(row,col)
                                    msg = 'Bands must cover 0 to 20000 Hz.'; return; end
if any(bands(:,2) <= bands(:,1)),   msg = 'Each band must have low < high.'; return; end
if any(bands(2:end,1) ~= bands(1:end-1,2))% check no gaps nor overlap
                                   msg = 'Bands must be contiguous and ordered.'; return; end
if 20000 > fs/2,                    msg = 'fs must be above 40 kHz.'; return; end % nyquist theory:largest_freq = fs/2
ok = true; msg = 'OK';
end
