DSP Final Project - Combined MATLAB Implementation
==================================================

Folder structure:
  DSP-Final-Project/
  ├── finalProject.m                  - Standalone IIR ECG filter design & compliance check
  ├── ECG/
  │   ├── main_ecg.m                  - Part I main script (ECG denoising, FIR/IIR, SNR, PSD, STFT)
  │   ├── load_ecg.m                  - ECG loader (.dat 212, .csv, .mat, or synthetic fallback)
  │   ├── denoise_ecg.m               - Cascaded HP -> 50 Hz Notch -> LP pipeline
  │   └── calculate_snr.m             - Delay-aligned, transient-trimmed SNR calculation
  ├── Equalizer/
  │   ├── main_equalizer.m            - Part II main interactive speech equalizer script
  │   ├── preset_bands.m              - Eight speech-optimized preset bands (0-20 kHz)
  │   ├── custom_bands.m              - Custom band validation (4-12 bands, 0-20 kHz)
  │   ├── equalize_audio.m            - Multi-band filtering, gain scaling, and per-band analysis
  │   ├── sample_rate_conversion.m    - Upsampling, interpolation/anti-aliasing, downsampling
  │   └── voice.mp4                   - Sample speech test audio
  ├── Filters/
  │   ├── generate_window.m           - Hamming, Hann, Blackman windows from formulas
  │   ├── design_fir.m                - Window-based linear-phase FIR filter design
  │   ├── apply_filter.m              - Difference-equation FIR/IIR engine (causal & zero-phase)
  │   ├── design_butterworth.m        - Digital Butterworth filter design
  │   ├── design_chebyshev1.m         - Digital Chebyshev Type I filter design
  │   ├── design_chebyshev2.m         - Digital Chebyshev Type II filter design
  │   ├── bilinear_transform.m        - Bilinear analog-to-digital transformation
  │   └── analog_band_transform.m     - Analog lowpass-to-LP/HP/BP/BS frequency transforms
  ├── Analysis/
  │   ├── frequency_response.m        - Magnitude and phase response plots
  │   ├── impulse_response.m          - Unit impulse response using apply_filter
  │   ├── step_response.m             - Unit step response using apply_filter
  │   ├── pole_zero_analysis.m        - Pole-zero plot and causal stability check
  │   ├── compute_fft.m               - Radix-2 FFT implementation
  │   ├── compute_psd.m               - Welch Power Spectral Density
  │   └── compute_stft.m              - Short-Time Fourier Transform / Spectrogram
  ├── Data/
  │   ├── ECG/sample_ecg_360hz.csv    - Sample 10 s clean ECG signal at 360 Hz
  │   └── Audio/voice.mp4             - Sample speech test audio
  ├── Results/
  │   ├── ECG/                        - Part I ECG figures (fig01-fig13)
  │   └── Equalizer/                  - Part II Equalizer & resampling figures (fig14-fig24)
  └── Report/
      └── Technical Report.pdf        - Final compiled technical report

How to run:
  - Part I (ECG Denoising):     cd('ECG'); main_ecg
  - Part I (IIR Compliance):    finalProject
  - Part II (Speech Equalizer): cd('Equalizer'); main_equalizer
