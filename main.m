clear; clc; close all;

% Parametri
%videoFile = 'videos/video1.mov';
videoFile = 'videos/video2crop.mp4';
%outputFile = 'videos/video1out.mp4';
outputFile = 'videos/video2cropout.mp4';
alpha = 20;                  % Fattore di amplificazione
freqLow = 1.5;               % Frequenza minima
freqHigh = 2.0;              % Frequenza massima


% Caricamento del video
disp('Caricamento video...');

vid = VideoReader(videoFile);
frameRate = vid.FrameRate;
height = vid.Height;
width = vid.Width;

% Calcolo numero frame
numFrames = floor(vid.Duration * frameRate);


% Calcolo del livello della piramide
N = min(height, width);
level = round(log2(N / 15));

% Lettura dei frame
frames = zeros(height,width,3,numFrames,'double');
k = 1;
while hasFrame(vid)
    % Converte il frame in formato double
    frames(:,:,:,k) = im2double(readFrame(vid));
    k = k + 1;
end
numFrames = k-1;
frames = frames(:,:,:,1:numFrames);


% Costruzione della piramide gaussiana
disp('Costruzione piramide...');

temp = rgb2ntsc(frames(:,:,:,1));
for i=1:level
    % Riduce la risoluzione del frame
    temp = impyramid(temp,'reduce');
end

% Preallocazione della memoria
[redH,redW,~] = size(temp);
reducedVideo = zeros(redH,redW,3,numFrames);

% Riduzione di tutti i frame
for k=1:numFrames
    % Conversione nello spazio colore YIQ
    frame = rgb2ntsc(frames(:,:,:,k));
    for i=1:level
        frame = impyramid(frame,'reduce');
    end
    reducedVideo(:,:,:,k) = frame;
end


% Filtro temporale
disp('Filtro temporale...');

% FFT lungo la dimensione temporale
fftVideo = fft(reducedVideo, [], 4);

% Vettore delle frequenze
frequencies = (0:numFrames-1)*(frameRate/numFrames);

% Creazione filtro passa-banda
passBand = (frequencies >= freqLow & frequencies <= freqHigh);

% Inclusione delle frequenze simmetriche
passBand = passBand | (frequencies >= (frameRate - freqHigh) & frequencies <= (frameRate - freqLow));

% Azzeramento frequenze fuori banda
fftVideo(:,:,:,~passBand) = 0;

% Ritorno nel dominio del tempo
filteredVideo = real(ifft(fftVideo, [], 4));


% Amplificazione
disp('Amplificazione...');

amplifiedVideo = filteredVideo;
amplifiedVideo(:,:,2,:) = amplifiedVideo(:,:,2,:)*alpha;
amplifiedVideo(:,:,3,:) = amplifiedVideo(:,:,3,:)*alpha;

% Ricostruzione
disp('Ricostruzione video...');

writer = VideoWriter(outputFile,'MPEG-4');
writer.FrameRate = frameRate;
open(writer);

pulseSignal = zeros(numFrames,1);

for k = 1:numFrames
    yiqFrame = rgb2ntsc(frames(:,:,:,k));
    amplifiedFrame = amplifiedVideo(:,:,:,k);

    % Riporto del frame alla dimesione originale
    amplifiedFrame = imresize(amplifiedFrame, [height width], 'bicubic');
    
    % Creo una copia del frame originale per mantenere intatta la luminanza (Y)
    finalYiq = yiqFrame; 
    
    % Amplificazione solo dei canali della crominanza (I, Q)
    finalYiq(:,:,2) = yiqFrame(:,:,2) + amplifiedFrame(:,:,2); 
    finalYiq(:,:,3) = yiqFrame(:,:,3) + amplifiedFrame(:,:,3); 
    
    % Calcolo del segnale medio
    pulseSignal(k) = mean(finalYiq(:,:,2), 'all'); 
    
     % Conversione in RGB e salvataggio
    finalRgb = ntsc2rgb(finalYiq);
    finalRgb = max(0, min(1, finalRgb));
    writeVideo(writer, finalRgb);
end
close(writer);


% Calcolo battiti
disp('Calcolo BPM...');

% Rimuove il trend e centra il segnale
pulseSignal = detrend(pulseSignal);
pulseSignal = pulseSignal - mean(pulseSignal);

% FFT del segnale
pulseFFT = abs(fft(pulseSignal));

% Vettore delle frequenze
frequencies = (0:numFrames-1)*(frameRate/numFrames);

% Considera solo la banda di interesse
validIdx = frequencies>=freqLow & frequencies<=freqHigh & frequencies<=frameRate/2;

validSpectrum = pulseFFT(validIdx);
validFreq = frequencies(validIdx);

% Individua il picco principale
[~,idx] = max(validSpectrum);

% Calcolo BPM
bpm = validFreq(idx)*60;

% Stampa dei risultati e grafico
fprintf('\n');
fprintf('==============================\n');
fprintf('Battito Cardiaco Stimato\n');
fprintf('%.1f BPM\n',bpm);
fprintf('==============================\n');

% Grafici dei risultati
figure;

% Segnale nel tempo
subplot(2, 1, 1);
time = (0:numFrames-1)/frameRate;
plot(time, pulseSignal, 'b', 'LineWidth', 1.5);
grid on;
xlabel('Tempo (s)');
ylabel('Variazione Cromatica');
title(sprintf('Frequenza Cardiaca: %.1f BPM', bpm));

% Spettro in frequenza
subplot(2, 1, 2);

% Conversione dell'asse X in BPM
asseX_BPM = validFreq * 60; 
plot(asseX_BPM, validSpectrum, 'r', 'LineWidth', 1.5);
hold on;

% Evidenzia il picco trovato
plot(bpm, max(validSpectrum), 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 6);
hold off;
grid on;
xlabel('Frequenza Cardiaca (BPM)');
ylabel('Ampiezza Spettrale');
title('Spettro delle Frequenze');