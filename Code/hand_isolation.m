% This is the final algorithm for isolating the hand position. This will be
% combined with the isolated fretboard for the processed image.

function I_final = hand_isolation(I)

% Separate RGB channels
I_double = im2double(I);

R = I_double(:,:,1);
G = I_double(:,:,2);
B = I_double(:,:,3);

% Enhance reddish regions for skin tone
I_enhanced = R - (G + B)/2;

% Normalize intensity
I_color = mat2gray(I_enhanced);

% Apply Gaussian smoothing
I_color_smoothed = imgaussfilt(I_color, 2);

% Apply Otsu's thresholding
T = graythresh(I_color_smoothed);
I_binary = imbinarize(I_color_smoothed, T);

% Apply morphological opening with r = 6
SE = strel('disk', 6);
I_opened = imopen(I_binary, SE);

% Extract largest connected component
I_final = bwareafilt(I_opened, 1);

end