% This is the final algorithm for isolating the fretboard. This will be
% combined with the isolated hand for the processed image.

function E_final = fretboard_isolation(I)

% Convert to grayscale
I_gray = im2gray(I);

% Apply contrast stretching
lim = stretchlim(I_gray);
I_stretched = imadjust(I_gray, lim, []);

% Apply median filtering
I_filtered = medfilt2(I_stretched, [3 3]);

% Apply Sobel edge detection
E = edge(I_filtered, 'Sobel');

% Calculate local edge density using an averaging filter
H = fspecial('average', [15 15]);
E_density = imfilter(double(E), H, 'replicate');

% Normalize intensity
E_density = mat2gray(E_density);

% Threshold high edge density regions
T = graythresh(E_density);
E_binary = imbinarize(E_density, T);

% Connect neighboring regions
SE = strel('disk', 5);
E_closed = imclose(E_binary, SE);

% Remove small foreground objects
E_cleaned = bwareaopen(E_closed, 150);

% Fill enclosed holes
E_final = imfill(E_cleaned, 'holes');

end