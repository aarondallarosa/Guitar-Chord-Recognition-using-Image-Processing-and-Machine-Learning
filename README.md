# Guitar Chord Recognition Using Digital Image Processing and Machine Learning

## Author: Aaron DallaRosa – Texas A&M Computer Engineering

**Thank you for visiting this repository!**

---

## Table of Contents

- [Introduction](#introduction)
- [Project Overview](#project-overview)
- [Digital Image Processing](#digital-image-processing)
  - [Hand Isolation](#hand-isolation)
  - [Fretboard Isolation](#fretboard-isolation)
  - [Combined Segmentation](#combined-segmentation)
- [Machine Learning](#machine-learning)
- [Results](#results)
- [Dataset](#dataset)
- [Running the Project](#running-the-project)

---

## Introduction

This project was developed for ECEN 447: Digital Image Processing at Texas A&M University. The objective of this project was to develop an algorithm capable of recognizing guitar chords through images rather than audio signals.

By utilizing various intensity transformations, spatial filtering techniques, edge detection, and mathematical morphology, I developed an algorithm that isolates the hand and guitar fretboard. These processed images are then supplied to a machine learning classifier to determine the chord being played.

This project combines my interests in music, signal processing, and computer engineering while exploring the practical applications of digital image processing.

---

## Project Overview

The algorithm currently recognizes six guitar chords:

- C Major
- A Minor
- E Minor
- G Major
- F Major
- D Minor

The project is divided into two primary components:

- **MATLAB:** Digital image processing and foreground segmentation.
- **Python:** Feature extraction, machine learning, and chord classification.

### System Pipeline

```text
Original RGB Image
        |
Image Standardization
        |
Hand Isolation + Fretboard Isolation
        |
Combined Foreground Segmentation
        |
HOG Feature Extraction
        |
SVM Classification
        |
Predicted Guitar Chord
```

---

## Digital Image Processing

### Hand Isolation

![Hand Isolation Algorithm](sample_images/isolated_hand.png)

The hand isolation algorithm utilizes color-based intensity transformations to distinguish the hand from the background. By enhancing the reddish tones of the original image, the hand becomes more distinguishable from surrounding objects. Spatial filtering and mathematical morphology are then applied to minimize unwanted structures while retaining the overall geometry of the hand.

The finalized algorithm consists of:

1. RGB channel separation.
2. Reddish-tone intensity enhancement.
3. Intensity normalization.
4. Gaussian smoothing.
5. Otsu's thresholding.
6. Morphological opening using a disk with a radius of 6 pixels.
7. Largest connected component extraction.

**Source File:** [hand_isolation.m](Code/hand_isolation.m)

---

### Fretboard Isolation

![Fretboard Isolation Algorithm](sample_images/isolated_fretboard.png)

The fretboard isolation algorithm utilizes the concentration of edges produced by the guitar strings, frets, and fretboard boundaries. Instead of attempting to isolate the fretboard based solely on its intensity, I calculated the local edge density of the Sobel edge image.

Regions containing a high concentration of edges are represented by brighter intensities, allowing the fretboard to be distinguished from surrounding objects. Thresholding and mathematical morphology are then applied to produce a more complete representation of the fretboard.

The finalized algorithm consists of:

1. Grayscale conversion.
2. Contrast stretching.
3. Median filtering.
4. Sobel edge detection.
5. Local edge density calculation using a 15 × 15 averaging filter.
6. Intensity normalization and Otsu's thresholding.
7. Morphological closing using a disk with a radius of 5 pixels.
8. Area opening.
9. Hole filling.

**Source File:** [fretboard_isolation.m](Code/fretboard_isolation.m)

---

### Combined Segmentation

![Final Processed Image](sample_images/processed_image.png)

The isolated foreground objects are combined into a single grayscale image with three distinct intensity levels:

| Object | Normalized Intensity |
|---|---:|
| Background | 0 |
| Fretboard | 0.5 |
| Hand | 1 |

The hand is represented in white, the fretboard in gray, and the background in black. Wherever the two foreground objects overlap, the hand is given priority.

The purpose of including the fretboard was to provide additional spatial information regarding the position of the hand relative to the guitar neck, particularly when the camera angle was adjusted. This representation retains the primary geometry of the hand while incorporating information about its surroundings.

**Source Files:**

- [Single Image Processing](Code/single_img_alg.m)
- [Dataset Processing](Code/main.m)
- [View All Sample Images](sample_images)

---

## Machine Learning

The machine learning portion of the project was implemented in Python to evaluate the effectiveness of the digital image processing algorithms.

Histogram of Oriented Gradients (HOG) was utilized for feature extraction, followed by a Support Vector Machine (SVM) for classification.

Three feature representations were evaluated:

- **Hand:** Features extracted exclusively from the isolated hand.
- **Combined:** Features extracted from the combined grayscale image.
- **Weighted:** Hand and fretboard features extracted separately, with a reduced weighting of 0.25 applied to the fretboard features.

**Source Files:**

- [Chord Classifier](Code/chord_classifier.py)
- [Independent Test Classifier](Code/test_classifier.py)
- [Single Image Classifier](Code/image_classifier.py)

---

## Results

### Five-Fold Cross-Validation

The three feature representations were evaluated using a dataset consisting of 460 images.

| Feature Representation | Correct Classifications | Accuracy |
|---|---:|---:|
| Hand | 417/460 | **90.65%** |
| Combined | 404/460 | 87.83% |
| Weighted | 416/460 | 90.43% |

Although the inclusion of the fretboard was initially expected to improve classification accuracy, the isolated hand yielded the best results. Inconsistencies in the fretboard segmentation potentially introduced unwanted features, reducing the overall classification accuracy.

By reducing the influence of the fretboard, the weighted approach achieved comparable results to the isolated hand. A key takeaway from this experiment was that incorporating additional image features does not necessarily improve classification performance.

### Independent Testing

The weighted classifier was evaluated using an additional dataset of 30 images reserved for independent testing.

| Metric | Result |
|---|---:|
| Test Images | 30 |
| Correct Classifications | 26 |
| Incorrect Classifications | 4 |
| Overall Accuracy | **86.67%** |

The F major, G major, and D minor chords were correctly classified in every independent test example. The misclassifications occurred between A minor, C major, and E minor, potentially due to similarities in their hand geometries.

---

## Dataset

The project utilizes an original dataset captured using an iPhone camera. Images were collected at varying angles to evaluate the robustness of the digital image processing algorithms.

| Guitar Chord | Training Images |
|---|---:|
| Am | 46 |
| Cmaj | 79 |
| Dm | 78 |
| Em | 85 |
| Fmaj | 88 |
| Gmaj | 84 |
| **Total** | **460** |

An additional 30 images were reserved for independent testing.

**Total Dataset Size: 490 Images**

The processed images are stored in TIFF format to preserve the segmentation intensity values.

---

## Running the Project

### Requirements

- MATLAB
- MATLAB Image Processing Toolbox
- Python 3
- NumPy
- Pillow
- Scikit-learn
- Matplotlib
- Joblib

### Python Dependencies

```bash
pip install numpy pillow scikit-learn matplotlib joblib
```

### Image Processing

1. Extract the dataset archives if necessary.
2. Open the MATLAB code directory.
3. Update local directory paths to match your system.
4. Run `main.m` to process the training dataset.
5. Run `test_database.m` to process the independent test dataset.

Alternatively, use `single_img_alg.m` to process an individual image.

### Machine Learning

Navigate to the `Code` directory.

Train and evaluate the classifier:

```bash
python chord_classifier.py
```

Evaluate the trained classifier using the independent test dataset:

```bash
python test_classifier.py
```

Classify an individual processed image:

```bash
python image_classifier.py
```

Update the input image path in `image_classifier.py` before running the script.

---

**Thank you for checking out my project. Stay tuned for more updates!**
