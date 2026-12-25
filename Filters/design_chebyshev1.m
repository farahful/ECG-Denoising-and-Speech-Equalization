function [b,a,z,p,k] = design_chebyshev1(N,Rp,fc,fs,ftype)
% Designs a digital Chebyshev Type I filter (ripple in the passband)
% Rp = passband ripple in dB, fc = passband edge in Hz

% Step 1: analog low-pass prototype
[z,p,k] = chebyshev1_prototype(N,Rp);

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

function [z,p,k] = chebyshev1_prototype(N,Rp)
% Chebyshev I prototype: N poles on an ellipse

e  = (10^(Rp/10) - 1)^0.5;          % ripple factor
mu = asinh(1/e)/N;                  % sets the size of the ellipse

z = [];                             % no zeros
p = zeros(N,1);
k = 1;
for i = 1:N
    theta = pi*(2*i-1)/(2*N);
    p(i) = -sinh(mu)*sin(theta) + 1i*cosh(mu)*cos(theta);
    k = k * (-p(i));                % gain = product of (-poles)
end
k = real(k);

% For even N the DC gain is at the bottom of the ripple (-Rp dB)
if (-1)^N == 1
    k = k / (1 + e^2)^0.5;
end
end