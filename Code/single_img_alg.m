% This file is used for a single image that can be ran through the ML
% Algorithm

% Extract image
filename = 'sample_images/g_chord.tif';
I = imread(filename);

% Standardize image resolution
I = imresize(I, 320 / max(size(I,1), size(I,2)));

% Apply hand isolation algorithm
I_hand = hand_isolation(I);

% Apply fretboard isolation algorithm
I_fretboard = fretboard_isolation(I);

% Initialize black background
I_combined = zeros(size(I_hand));

% Assign half intensity to fretboard
I_combined(I_fretboard) = 0.5;

% Assign full intensity to hand
I_combined(I_hand) = 1;

% Display results
figure;

subplot(1,4,1);
imshow(I);
title('Original Image');

subplot(1,4,2);
imshow(I_hand);
title('Isolated Hand');

subplot(1,4,3);
imshow(I_fretboard);
title('Isolated Fretboard');

subplot(1,4,4);
imshow(I_combined);
title('Combined Image');

sgtitle('Guitar Chord Recognition');

% Extract original filename
[folder, name, ~] = fileparts(filename);

% Extract original filename
[~, name, ~] = fileparts(filename);

% Define output directory
outputFolder = 'sample_images';

% Save isolated hand
imwrite(I_hand, ...
    fullfile(outputFolder, [name '_hand.tif']), ...
    'Compression', 'none');

% Save isolated fretboard
imwrite(I_fretboard, ...
    fullfile(outputFolder, [name '_fretboard.tif']), ...
    'Compression', 'none');

% Save combined processed image
imwrite(im2uint8(I_combined), ...
    fullfile(outputFolder, [name '_processed.tif']), ...
    'Compression', 'none');

disp('Image processing complete!');