clear; clc; close all;

% File di input e output
videoFile  = 'videos/video1.mov';
outputFile = 'videos/video1crop.mp4'; 
vid = VideoReader(videoFile);

% Intervallo da elaborare
tStart = 0;    
tEnd   = vid.Duration;

% Legge il primo frame
vid.CurrentTime = tStart;
frame = readFrame(vid);

% Selezione della regione da ritagliare
figure;
imshow(frame);
roi = drawrectangle;
position = round(roi.Position);
close;

% Torna all'inizio del video
vid.CurrentTime = tStart;

% Crea il video di output
writer = VideoWriter(outputFile, 'MPEG-4');
writer.FrameRate = vid.FrameRate;
open(writer);

% Ritaglia tutti i frame
while hasFrame(vid)

    if vid.CurrentTime > tEnd
        break;
    end

    frame = readFrame(vid);

    % Applica il ritaglio
    crop = imcrop(frame, position);

    % Salva il frame ritagliato
    writeVideo(writer, crop);

end

close(writer);

disp(['Video salvato: ' outputFile]);