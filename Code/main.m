% This file processes the entire dataset using the final DIP algorithm
% which is then used to train

baseFolder = 'C:\Users\walti\OneDrive\Desktop\TAMU\Fall 26\ECEN 447\Final Project\Code';

addpath(baseFolder);

chords = {'Cmaj', 'Am', 'Em', 'Gmaj', 'Fmaj', 'Dm'};

totalProcessed = 0;

for c = 1:length(chords)

    inputFolder = fullfile(baseFolder, 'PNG_files', chords{c});
    outputFolder = fullfile(baseFolder, 'processed_dataset', chords{c});

    % Create output directory
    if ~exist(outputFolder, 'dir')
        mkdir(outputFolder);
    end

    % Extract original image files
    files = [dir(fullfile(inputFolder, '*.png'));
             dir(fullfile(inputFolder, '*.jpg'));
             dir(fullfile(inputFolder, '*.jpeg'))];

    for k = 1:length(files)

        % Extract image
        I = imread(fullfile(inputFolder, files(k).name));

        % Standardize image resolution
        I = imresize(I, 320 / max(size(I,1), size(I,2)));

        % Isolate hand position
        I_hand = hand_isolation(I);

        % Isolate guitar fretboard
        I_fretboard = fretboard_isolation(I);

        % Combine isolated foreground objects
        I_final = zeros(size(I_hand));

        % Set fretboard intensity to 0.5
        I_final(I_fretboard) = 0.5;

        % Set hand intensity to 1
        I_final(I_hand) = 1;

        % Extract original filename
        [~, name, ~] = fileparts(files(k).name);

        % Save processed image
        imwrite(im2uint8(I_final), ...
            fullfile(outputFolder, [name '_processed.tif']), ...
            'Compression', 'none');

        totalProcessed = totalProcessed + 1;

    end
end

fprintf('Processing complete! %d images processed.\n', totalProcessed);