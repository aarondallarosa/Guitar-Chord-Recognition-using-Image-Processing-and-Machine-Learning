% Convert PNG files to TIFF files for processing
baseFolder = 'C:\Users\walti\OneDrive\Desktop\TAMU\Fall 26\ECEN 447\Final Project\Code';

chords = {'Cmaj', 'Am', 'Em', 'Gmaj', 'Fmaj', 'Dm'};

for c = 1:length(chords)

    inputFolder = fullfile(baseFolder, 'PNG_files', chords{c});
    outputFolder = fullfile(baseFolder, 'unprocessed_dataset', chords{c});

    if ~exist(outputFolder, 'dir')
        mkdir(outputFolder);
    end

    files = [dir(fullfile(inputFolder, '*.png'));
             dir(fullfile(inputFolder, '*.jpg'));
             dir(fullfile(inputFolder, '*.jpeg'))];

    for k = 1:length(files)

        I = imread(fullfile(inputFolder, files(k).name));

        [~, name, ~] = fileparts(files(k).name);

        imwrite(I, fullfile(outputFolder, [name '.tif']), ...
            'Compression', 'none');

    end
end

disp('Conversion complete!');