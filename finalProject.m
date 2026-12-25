% Designs and tests the four ECG filters
close all
clear
clc

root_dir = fileparts(mfilename('fullpath'));
addpath(fullfile(root_dir, 'Filters'));
addpath(fullfile(root_dir, 'Analysis'));

fs = 360;       % ECG sampling frequency

% 1) Butterworth high-pass: removes baseline wander
[b1,a1,z1,p1] = design_butterworth(2,0.5,fs,'high');
b1, a1
[H1,f] = frequency_response(b1,a1,fs,'Butterworth HPF 0.5 Hz');
impulse_response(b1,a1,1000,'Butterworth HPF 0.5 Hz');
step_response(b1,a1,1000,'Butterworth HPF 0.5 Hz');
[z1,p1,stable1] = pole_zero_analysis(b1,a1,z1,p1,'Butterworth HPF 0.5 Hz');

% 2) Butterworth notch: removes 50 Hz power-line noise
[b2,a2,z2,p2] = design_butterworth(2,[49 51],fs,'stop');
b2, a2
H2 = frequency_response(b2,a2,fs,'Butterworth Notch 50 Hz');
impulse_response(b2,a2,300,'Butterworth Notch 50 Hz');
step_response(b2,a2,300,'Butterworth Notch 50 Hz');
[z2,p2,stable2] = pole_zero_analysis(b2,a2,z2,p2,'Butterworth Notch 50 Hz');

% 3) Chebyshev I low-pass: reduces muscle noise
[b3,a3,z3,p3] = design_chebyshev1(6,0.5,100,fs,'low');
b3, a3
H3 = frequency_response(b3,a3,fs,'Chebyshev I LPF 100 Hz');
impulse_response(b3,a3,100,'Chebyshev I LPF 100 Hz');
step_response(b3,a3,100,'Chebyshev I LPF 100 Hz');
[z3,p3,stable3] = pole_zero_analysis(b3,a3,z3,p3,'Chebyshev I LPF 100 Hz');

% 4) Chebyshev II low-pass: reduces muscle noise
[b4,a4,z4,p4] = design_chebyshev2(6,40,130,fs,'low');
b4, a4
H4 = frequency_response(b4,a4,fs,'Chebyshev II LPF 130 Hz');
impulse_response(b4,a4,100,'Chebyshev II LPF 130 Hz');
step_response(b4,a4,100,'Chebyshev II LPF 130 Hz');
[z4,p4,stable4] = pole_zero_analysis(b4,a4,z4,p4,'Chebyshev II LPF 130 Hz');

% 5) Check the specifications (in dB)
M1 = 20*log10(abs(H1)+1e-12);
M2 = 20*log10(abs(H2)+1e-12);
M3 = 20*log10(abs(H3)+1e-12);
M4 = 20*log10(abs(H4)+1e-12);

all_stable         = stable1 & stable2 & stable3 & stable4   % must be 1
HPF_max_below_0p05 = max(M1(f<=0.05))             % baseline attenuation
HPF_min_above_1    = min(M1(f>=1))                % loss in the ECG band
Notch_max_near_50  = max(M2(f>=49.8 & f<=50.2))   % 50 Hz attenuation
Notch_min_outside  = min(M2(f<=47 | f>=53))       % loss outside the notch
Cheb1_min_passband = min(M3(f<=100))              % must be >= -0.5
Cheb1_max_stopband = max(M3(f>=130))
Cheb2_min_passband = min(M4(f<=100))
Cheb2_max_stopband = max(M4(f>=130))              % must be <= -40