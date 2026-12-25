# ECG Denoising and Speech Equalization

Two MATLAB applications share a set of FIR and IIR filters for processing biomedical signals and speech.

- **ECG denoising** compares seven filter configurations on the same noisy ECG. It measures how much each improves the signal-to-noise ratio (SNR) after filtering out baseline drift, 50 Hz interference, and muscle noise. [Compare the filtered signals](Results/ECG/fig10_ecg_comparison.png).
- **Speech equalization** lets you adjust gain across eight preset bands or define 4–12 custom bands. You can listen to the result, inspect the spectrum, and export the audio at different sample rates. [Compare the spectra](Results/Equalizer/fig21_eq_fft_psd.png).

## Project structure

```text
.
├── finalProject.m                 Design and check the ECG IIR filters
├── ECG/
│   ├── main_ecg.m                 Run the denoising comparison
│   ├── load_ecg.m                 Load the ECG and add test noise
│   ├── denoise_ecg.m              Apply high-pass, notch, and low-pass filters
│   └── calculate_snr.m            Measure SNR before and after filtering
├── Equalizer/
│   ├── main_equalizer.m           Run the interactive equalizer
│   ├── preset_bands.m             Define the eight preset bands
│   ├── custom_bands.m             Check user-defined frequency ranges
│   ├── equalize_audio.m           Filter and adjust gain by band
│   ├── sample_rate_conversion.m   Resample the output
│   └── voice.mp4                  Sample recording
├── Filters/                       FIR, Butterworth, and Chebyshev I/II filters
├── Analysis/                      Filter responses, FFT, Welch PSD, and STFT
├── Data/                          Sample ECG and audio files
├── Results/                       ECG and equalizer plots
└── Report/
    └── Technical Report.pdf
```

## Run in MATLAB

Set MATLAB’s current folder to the project root. Run any one of these commands in the Command Window.

| Task | Command |
| --- | --- |
| Compare ECG filters | `run('ECG/main_ecg.m')` |
| Check IIR filter specifications | `finalProject` |
| Start the speech equalizer | `run('Equalizer/main_equalizer.m')` |

For the equalizer, enter `voice.mp4` at the filename prompt to use the sample recording.

## Report

[Read the technical report (PDF)](Report/Technical%20Report.pdf)
