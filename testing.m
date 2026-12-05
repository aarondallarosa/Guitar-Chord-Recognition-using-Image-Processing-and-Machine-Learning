% This is a test file where I applied different approaches to determine the
% proper method for my main script

% Extract Image
I = imread('C:\Users\walti\OneDrive\Documents\GitHub\Guitar-Chord-Recognition-using-Image-Processing-and-Machine-Learning\Code\PNG_files\Fmaj\IMG_4333_046.png');figure;
imshow(I);
title('Original Guitar Chord Image');

% Convert to grayscale
I_gray = im2gray(I);

% Apply contrast stretching
lim = stretchlim(I_gray);
I_stretched = imadjust(I_gray, lim, []);

% Apply smoothing to reduce noise
I_smoothed = imgaussfilt(I_stretched, 2);


figure;
subplot(1,3,1);
imshow(I_gray);
title('Grayscale');

subplot(1,3,2);
imshow(I_stretched);
title('Contrast Stretching');

subplot(1,3,3);
imshow(I_smoothed);
title('Gaussian Smoothing');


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

figure;
subplot(1,2,1);
imshow(I_smoothed);
title('Standard Grayscale Processing');

subplot(1,2,2);
imshow(I_color_smoothed);
title('Color-Based Processing');

% Otsu's thresholding
T = graythresh(I_color_smoothed);
I_binary = imbinarize(I_color_smoothed, T);

figure;
imshow(I_binary);
title('Binary Hand Segmentation');

% Apply MM Opening 
SE = strel('disk', 3);
I_opened = imopen(I_binary, SE);

figure;
imshow(I_opened);
title('Morphological Opening');

% Remove unwanted foreground
I_cleaned = bwareafilt(I_opened, 1);

figure;
imshow(I_cleaned);
title('Largest Connected Component');

% Apply MM Closing for skeleton
SE = strel('disk', 2);

I_closed = imclose(I_cleaned, SE);

figure;
imshow(I_closed);
title('Morphological Closing');

% Apply Skeleton Algorithm
% Here I am testing Skeleton methods but I am unhappy with the results 
I_skeleton = bwmorph(I_closed, 'skel', Inf);

figure;
imshow(I_skeleton);
title('Hand Skeleton');

I_skeleton2 = bwskel(I_closed, ...
    'MinBranchLength', 10);

figure;
subplot(1,3,1);
imshow(I_closed);
title('Closed Image');

subplot(1,3,2);
imshow(I_skeleton);
title('Original Skeleton');

subplot(1,3,3);
imshow(I_skeleton2);
title('Pruned Skeleton');


% Apply Reconstruction 
% This is going to be the final product for the ML alg
% Apply reconstruction using the opened image
% Loop through to determine ideal SE
figure;
for r = 1:6

    SE = strel('disk', r);

    I_test = imopen(I_binary, SE);
    I_test = bwareafilt(I_test, 1);

    subplot(2,3,r);
    imshow(I_test);
    title(['Radius = ' num2str(r)]);

end

% r = 6 yields the best results and this algorithm will be used in the main
% image processing algorithm

% Save the processed image with r = 6
imwrite(I_test, 'sample_images/c_processed.tif');


% I am going to include the fretboard of the guitar to see if it yields
% more distinguishable result
% Fretboard Segmentation - Directional Approach

% Convert original image to grayscale
F_gray = im2double(im2gray(I));

% Reduce string and fret artifacts
F_filtered = medfilt2(F_gray, [5 5]);
F_smoothed = imgaussfilt(F_filtered, 2);

% Isolate darker regions using a stricter threshold
T_fret = graythresh(F_smoothed);
F_binary = F_smoothed < (T_fret - 0.05);

% Directional opening to isolate elongated objects
SE = strel('line', 30, 20);
F_opened = imopen(F_binary, SE);

% Connect fragmented fretboard regions
SE = strel('line', 20, 20);
F_closed = imclose(F_opened, SE);

% Smooth fretboard boundaries
SE = strel('disk', 3);
F_closed = imclose(F_closed, SE);

% Fill enclosed holes
F_filled = imfill(F_closed, 'holes');

% Remove small disconnected regions
F_final = bwareaopen(F_filled, 150);

% Exclude hand
F_final(I_test) = 0;

% Combine hand and fretboard
I_combined = zeros(size(I_test));
I_combined(F_final) = 0.4;
I_combined(I_test) = 1;

% Display results
figure;

subplot(2,3,1);
imshow(F_gray);
title('Grayscale');

subplot(2,3,2);
imshow(F_binary);
title('Dark Region Thresholding');

subplot(2,3,3);
imshow(F_opened);
title('Directional Opening');

subplot(2,3,4);
imshow(F_closed);
title('Directional Closing');

subplot(2,3,5);
imshow(F_final);
title('Final Fretboard');

subplot(2,3,6);
imshow(I_combined);
title('Combined Image');

% Edge Detection

% Convert original image to grayscale
I_gray = im2gray(I);

% Apply contrast stretching
lim = stretchlim(I_gray);
I_stretched = imadjust(I_gray, lim, []);

% Apply median filtering
I_filtered = medfilt2(I_stretched, [3 3]);

% Apply Sobel edge detection
E_sobel = edge(I_filtered, 'Sobel');

% Apply Laplacian mask
H_laplacian = fspecial('laplacian', 0);
E_laplacian = imfilter(im2double(I_filtered), ...
    H_laplacian, 'replicate');

% Normalize Laplacian magnitude
E_laplacian = mat2gray(abs(E_laplacian));

% Apply high-pass mask
H_highpass = [-1 -1 -1;
    -1  8 -1;
    -1 -1 -1];

E_highpass = imfilter(im2double(I_filtered), ...
    H_highpass, 'replicate');

% Normalize high-pass magnitude
E_highpass = mat2gray(abs(E_highpass));

% Display comparison
figure;

subplot(2,2,1);
imshow(I_filtered);
title('Median Filtering');

subplot(2,2,2);
imshow(E_sobel);
title('Sobel Edge Detection');

subplot(2,2,3);
imshow(E_laplacian);
title('Laplacian Filtering');

subplot(2,2,4);
imshow(E_highpass);
title('High-Pass Filtering');

sgtitle('Spatial Mask Comparison');