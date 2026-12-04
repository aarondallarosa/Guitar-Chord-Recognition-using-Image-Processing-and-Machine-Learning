% This is a test file where I applied different approaches to determine the
% proper method for my main script

% Extract Image
I = imread('sample_images/c_chord.tif');
figure;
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

% r = 6 yields the best results and this algoritm will be used in the main
% image processing algorithm

% Save the processed image with r = 6
imwrite(I_test, 'sample_images/c_processed.tif');
