function [H,f,mag_dB,phase_deg] = frequency_response(b,a,fs,name)
% Calculates and plots the magnitude and phase responses

% Step 1: calculate H from 0 to fs/2
w = linspace(0,pi,8192);
H = freqz(b,a,w);
f = w*fs/(2*pi);                        % convert to Hz

% Step 2: magnitude in dB and phase in degrees
mag_dB    = 20*log10(abs(H) + 1e-12);   % 1e-12 avoids log10(0)
phase_deg = angle(H)*180/pi;

% Step 3: plot
figure
subplot(2,1,1)
plot(f,mag_dB)
grid on
title([name ' - Magnitude Response'])
xlabel('Frequency (Hz)')
ylabel('Magnitude (dB)')

subplot(2,1,2)
plot(f,phase_deg)
grid on
title([name ' - Phase Response'])
xlabel('Frequency (Hz)')
ylabel('Phase (degrees)')
end