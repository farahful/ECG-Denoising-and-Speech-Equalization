function bands = preset_bands()
% Default frequency ranges used by the equalizer.
% Eight preset bands, each row = [low high] in Hz.
bands = [0 200; 200 500; 500 1000; 1000 2000; 2000 4000; 4000 6000; 6000 10000; 10000 20000];
end
