English | [Italiano](README.it.md)

# Heartbeat Extraction from Video

Estimates the heart rate from a face video using Eulerian Video Magnification, following the method of [Wu et al., SIGGRAPH 2012](https://people.csail.mit.edu/mrub/evm/).

![MATLAB](https://img.shields.io/badge/MATLAB-0076A8)
![Image Processing Toolbox](https://img.shields.io/badge/Image%20Processing%20Toolbox-0076A8)
![Eulerian Video Magnification](https://img.shields.io/badge/Eulerian%20Video%20Magnification-555555)

**Authors:** Eglantin Jani ([@eglantinjani](https://github.com/eglantinjani))

**Period:** June 2026

## Context

Project developed for the **Image Processing** course.

## Features

- Face crop of the video with a selectable region
- Gaussian pyramid downsampling in the YIQ color space
- Ideal temporal band-pass filter via FFT
- Chrominance amplification and reconstruction of the magnified video
- Heart rate estimate in BPM from the spectral peak

## Usage

Requires MATLAB with the Image Processing Toolbox.

1. Put the videos in `videos/`.
2. Optional: run `face.m` to crop the face.
3. Set `videoFile`, `outputFile`, `alpha`, `freqLow` and `freqHigh` in `main.m` and run it.

## Data

Pulse oximeter readings taken during each video, used as reference.

## Results

Five videos compared with a pulse oximeter.

| Video | Expected BPM | Full, 0.83 Hz | Full, 1.00 Hz | Face, 0.83 Hz | Face, 1.00 Hz |
|---|---|---|---|---|---|
| video1 | 75 | 58.9 | 81.0 | 58.9 | 81.0 |
| video2 | 96 | 62.1 | 62.1 | 67.7 | 67.7 |
| video3 | 67 | 50.9 | 63.7 | 50.9 | 63.7 |
| video4 | 67 | 62.8 | 62.8 | 62.8 | 62.8 |
| video5 | 91 | 97.0 | 97.0 | 90.9 | 90.9 |

Cropping the face lowers the error on video5 from 6.6% to 0.1%. Raising the lower cutoff to 1.50 Hz brings video2 to 90.3 BPM.

![Video 5, face only](results/video5-face-100hz.png)

## Structure

```
heartbeat-from-video/
├── data/               # oximeter readings
├── results/            # BPM analysis plots
├── face.m              # face crop
└── main.m              # Eulerian Video Magnification and BPM estimate
```

## License

MIT
