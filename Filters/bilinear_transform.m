% Converts an analog filter (zeros, poles, gain) to a digital filter
function [zd,pd,kd] = bilinear_transform(z,p,k,fs)
%s = c·(z − 1)/(z + 1), c = 2·fs

z = z(:);
p = p(:);
c = 2*fs;

% Step 1: move zeros and poles from s-plane to z-plane
zd = (c + z) ./ (c - z);
pd = (c + p) ./ (c - p);

% Step 2: zeros at infinity move to z = -1
d  = length(p) - length(z);
zd = [zd ; -ones(d,1)];

% Step 3: calculate the new gain
kd = k;
for i = 1:length(z)
    kd = kd * (c - z(i));
end
for i = 1:length(p)
    kd = kd / (c - p(i));
end
kd = real(kd);
end