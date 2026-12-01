[English](README.md) | Italiano

# Heartbeat Extraction from Video

Stima della frequenza cardiaca da un video del volto con la Eulerian Video Magnification, secondo il metodo di [Wu et al., SIGGRAPH 2012](https://people.csail.mit.edu/mrub/evm/).

![MATLAB](https://img.shields.io/badge/MATLAB-0076A8)
![Image Processing Toolbox](https://img.shields.io/badge/Image%20Processing%20Toolbox-0076A8)
![Eulerian Video Magnification](https://img.shields.io/badge/Eulerian%20Video%20Magnification-555555)

**Autori:** Eglantin Jani ([@eglantinjani](https://github.com/eglantinjani))

**Periodo:** giugno 2026

## Contesto

Progetto sviluppato per il corso **Image Processing**.

## Funzionalità

- Ritaglio del volto con regione selezionabile
- Riduzione con piramide gaussiana nello spazio colore YIQ
- Filtro passa-banda temporale ideale tramite FFT
- Amplificazione della crominanza e ricostruzione del video amplificato
- Stima dei battiti in BPM dal picco dello spettro

## Uso

Richiede MATLAB con Image Processing Toolbox.

1. Mettere i video in `videos/`.
2. Facoltativo: eseguire `face.m` per ritagliare il volto.
3. Impostare `videoFile`, `outputFile`, `alpha`, `freqLow` e `freqHigh` in `main.m` ed eseguirlo.

## Dati

Letture del pulsossimetro fatte durante ogni video, usate come riferimento.

## Risultati

Cinque video confrontati con un pulsossimetro.

| Video | BPM attesi | Intero, 0.83 Hz | Intero, 1.00 Hz | Volto, 0.83 Hz | Volto, 1.00 Hz |
|---|---|---|---|---|---|
| video1 | 75 | 58.9 | 81.0 | 58.9 | 81.0 |
| video2 | 96 | 62.1 | 62.1 | 67.7 | 67.7 |
| video3 | 67 | 50.9 | 63.7 | 50.9 | 63.7 |
| video4 | 67 | 62.8 | 62.8 | 62.8 | 62.8 |
| video5 | 91 | 97.0 | 97.0 | 90.9 | 90.9 |

Il ritaglio del volto riduce l'errore su video5 dal 6.6% allo 0.1%. Alzando il taglio inferiore a 1.50 Hz, video2 arriva a 90.3 BPM.

![Video 5, solo volto](results/video5-face-100hz.png)

## Struttura

```
heartbeat-from-video/
├── data/               # letture del pulsossimetro
├── results/            # grafici dell'analisi dei BPM
├── face.m              # ritaglio del volto
└── main.m              # Eulerian Video Magnification e stima dei BPM
```

## Licenza

MIT
