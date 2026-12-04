% This file is used for a single image that can be ran through the ML
% Algorithm

% Extract PNG image
filename = 'amin_chord.png';
I = imread(filename);

% Extract original filename
[folder, name, ~] = fileparts(filename);

% Save original image as TIFF
imwrite(I, fullfile(folder, [name '.tif']), ...
    'Compression', 'none');


% Standardize image resolution
I = imresize(I, 320 / max(size(I,1), size(I,2)));

% Separate RGB channels
I_double = im2double(I);

R = I_double(:,:,1);
G = I_double(:,:,2);
B = I_double(:,:,3);

% Enhance reddish regions for skin tone
I_color = R - (G + B)/2;

% Normalize intensity
I_color = mat2gray(I_color);

% Apply Gaussian smoothing
I_color_smoothed = imgaussfilt(I_color, 2);

% Otsu's thresholding
T = graythresh(I_color_smoothed);
I_binary = imbinarize(I_color_smoothed, T);

% Apply MM Opening with r = 6
SE = strel('disk', 6);
I_opened = imopen(I_binary, SE);

% Extract largest connected component
I_final = bwareafilt(I_opened, 1);

% Save processed image
imwrite(I_final, fullfile(folder, [name '_processed.tif']), ...
    'Compression', 'none');

disp('Image processing complete!');