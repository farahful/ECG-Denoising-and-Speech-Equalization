function [h,n] = impulse_response(b,a,L,name)
% Calculates and plots the first L samples of the impulse response

% Step 1: create the unit impulse
n = 0:L-1;
delta = [1 zeros(1,L-1)];

% Step 2: filter it
h = apply_filter(b,a,delta);

% Step 3: plot (stem for short signals, plot for long ones)
figure
if L <= 150
    stem(n,h)
else
    plot(n,h)
end
grid on
title([name ' - Impulse Response'])
xlabel('n (samples)')
ylabel('h[n]')
end