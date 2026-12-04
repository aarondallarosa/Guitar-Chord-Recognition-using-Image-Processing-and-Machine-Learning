baseFolder = 'C:\Users\walti\OneDrive\Desktop\TAMU\Fall 26\ECEN 447\Final Project\Code';

chords = {'Cmaj', 'Am', 'Em', 'Gmaj', 'Fmaj', 'Dm'};

totalProcessed = 0;

for c = 1:length(chords)

    inputFolder = fullfile(baseFolder, 'unprocessed_dataset', chords{c});
    outputFolder = fullfile(baseFolder, 'processed_dataset', chords{c});

    % Create output directory
    if ~exist(outputFolder, 'dir')
        mkdir(outputFolder);
    end

    % Extract TIFF files
    files = dir(fullfile(inputFolder, '*.tif'));

    for k = 1:length(files)

        % Extract image
        I = imread(fullfile(inputFolder, files(k).name));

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

        % Extract original filename
        [~, name, ~] = fileparts(files(k).name);

        % Save processed image
        imwrite(I_final, ...
            fullfile(outputFolder, [name '_processed.tif']));

        totalProcessed = totalProcessed + 1;

    end
end

fprintf('Processing complete! %d images processed.\n', totalProcessed);