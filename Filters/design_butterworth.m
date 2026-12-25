function [b,a,z,p,k] = design_butterworth(N,fc,fs,ftype)
% Designs a digital Butterworth filter (fc = -3 dB cutoff in Hz)

% Step 1: analog low-pass prototype
[z,p,k] = butterworth_prototype(N);

% Step 2: pre-warp the cutoff frequency
W = 2*fs*tan(pi*fc/fs);

% Step 3: change to the required filter type
[z,p,k] = analog_band_transform(z,p,k,W,ftype);

% Step 4: analog to digital
[z,p,k] = bilinear_transform(z,p,k,fs);

% Step 5: get the coefficients
b = real(k * poly(z));
a = real(poly(p));
end

function [z,p,k] = butterworth_prototype(N)
% Butterworth prototype: N poles on a circle of radius 1

z = [];                             % no zeros
p = zeros(N,1);
for i = 1:N
    theta = pi*(2*i-1)/(2*N);       % pole angle
    p(i) = -sin(theta) + 1i*cos(theta);
end
k = 1;                              % gain = 1 at DC
end