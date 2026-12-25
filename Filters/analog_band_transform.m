function [z2,p2,k2] = analog_band_transform(z,p,k,W,ftype)
% Converts the low-pass prototype to low, high, bandpass or stop

z = z(:);
p = p(:);
d = length(p) - length(z);      % number of zeros at infinity

% Gain factor for 'high' and 'stop'
g = 1;
for i = 1:length(z)
    g = g * (-z(i));
end
for i = 1:length(p)
    g = g / (-p(i));
end

switch ftype
    case 'low'                  % s -> s/W
        z2 = z * W;
        p2 = p * W;
        k2 = k * W^d;

    case 'high'                 % s -> W/s
        z2 = [W ./ z ; zeros(d,1)];
        p2 = W ./ p;
        k2 = real(k * g);

    case 'bandpass'             % s -> (s^2 + W0^2)/(Bw*s)
        Bw   = W(2) - W(1);     % bandwidth
        W0sq = W(1) * W(2);     % center frequency squared
        zh = z * Bw/2;
        ph = p * Bw/2;
        zr = (zh.^2 - W0sq).^0.5;
        pr = (ph.^2 - W0sq).^0.5;
        z2 = [zh + zr ; zh - zr ; zeros(d,1)];
        p2 = [ph + pr ; ph - pr];
        k2 = k * Bw^d;

    case 'stop'                 % s -> Bw*s/(s^2 + W0^2)
        Bw   = W(2) - W(1);
        W0sq = W(1) * W(2);
        zh = (Bw/2) ./ z;
        ph = (Bw/2) ./ p;
        zr = (zh.^2 - W0sq).^0.5;
        pr = (ph.^2 - W0sq).^0.5;
        jW0 = 1i * W0sq^0.5;    % zeros at the notch center
        z2 = [zh + zr ; zh - zr ; jW0*ones(d,1) ; -jW0*ones(d,1)];
        p2 = [ph + pr ; ph - pr];
        k2 = real(k * g);
end
end