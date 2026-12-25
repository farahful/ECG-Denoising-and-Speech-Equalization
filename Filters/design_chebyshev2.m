% Designs a digital Chebyshev Type II filter (ripple in the stopband)
function [b,a,z,p,k] = design_chebyshev2(N,Rs,fc,fs,ftype)
% Rs = stopband attenuation in dB, fc = stopband edge in Hz

[z,p,k] = chebyshev2_prototype(N,Rs);   % Step 1: analog low-pass prototype
W = 2*fs*tan(pi*fc/fs);      % Step 2: pre-warp the cutoff frequency
[z,p,k] = analog_band_transform(z,p,k,W,ftype);      % Step 3: change to the required filter type
[z,p,k] = bilinear_transform(z,p,k,fs);  % Step 4: analog to digital
b = real(k * poly(z));       % Step 5: get the coefficients
a = real(poly(p));
end

% Chebyshev II prototype: inverse of Chebyshev I, with zeros on the jW axis
function [z,p,k] = chebyshev2_prototype(N,Rs)

e  = 1/(10^(Rs/10) - 1)^0.5;        % ripple factor
mu = asinh(1/e)/N;

z = [];
p = zeros(N,1);
k = 1;
for i = 1:N
    theta = pi*(2*i-1)/(2*N);

    % pole = 1 / (Chebyshev I pole)
    p(i) = 1/(-sinh(mu)*sin(theta) + 1i*cosh(mu)*cos(theta));
    k = k * (-p(i));

    % zero = j/cos(theta), skipped for the middle pole when N is odd
    if 2*i-1 ~= N
        z0 = 1i/cos(theta);
        z  = [z ; z0];
        k  = k / (-z0);
    end
end
k = real(k);                        % gain = 1 at DC
end