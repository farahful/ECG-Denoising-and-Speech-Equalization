function [s,n] = step_response(b,a,L,name)
% Calculates and plots the first L samples of the step response

% Step 1: create the unit step
n = 0:L-1;
u = ones(1,L);

% Step 2: filter it
s = apply_filter(b,a,u);

% Step 3: plot (stem for short signals, plot for long ones)
figure
if L <= 150
    stem(n,s)
else
    plot(n,s)
end
grid on
title([name ' - Step Response'])
xlabel('n (samples)')
ylabel('s[n]')
end