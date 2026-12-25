% Plots the poles and zeros and checks stability
% For FIR use: pole_zero_analysis(b,1,[],[],name)
function [z,p,stable] = pole_zero_analysis(b,a,z,p,name)

% Step 1: if z and p are empty, calculate them from b and a
if length(z) + length(p) == 0
    z = roots(b);
    p = roots(a);
    z = [z ; zeros(length(a)-length(b),1)];
    p = [p ; zeros(length(b)-length(a),1)];
end

% Step 2: stable if all poles are inside the unit circle
stable = max(abs(p)) < 1;

figure
if length(z) == 1
    zplane(b,a)         % zplane reads single numbers as coefficients
else
    zplane(z,p)
end
grid on
if stable
    title([name ' - Pole-Zero Plot (stable)'])
else
    title([name ' - Pole-Zero Plot (UNSTABLE)'])
end
end