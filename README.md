
# Guitar Chord Recognition Using DIP and ML
## Author: Aaron DallaRosa | Texas A&M Computer Engineer

**Thank you for visiting this repository!**

---

## Table of Contents
- [Introduction](#introduction)
- [Purpose](#purpose)
- [Supported Chords](#supported-chords)
- [Digital Image Processing](#digital-image-processing)
- [Image Processing Analysis](#image-processing-analysis)
- [Dataset](#dataset)
- [Machine Learning](#machine-learning)
- [Examples](#examples)
- [Results](#results)
- [Sources](#sources)

---

## Introduction

Currently, I am developing a guitar chord recognition algorithm utilizing digital image processing (DIP) in MATLAB and machine learning (ML) in Python. This project was developed for ECEN 447: Digital Image Processing at Texas A&M University.

The algorithm analyzes photographs of a guitarist's fretting hand and utilizes various spatial filtering, image segmentation, and mathematical morphology techniques to isolate the hand from its surroundings. The resulting images will be used to train a machine learning classifier to identify specific guitar chords based on their unique finger positioning and hand geometry.

This project combines my interests in music, computer vision, and electrical/computer engineering while expanding my understanding of practical image processing and machine learning applications.

---

## Purpose

With the increased popularity of short-form media, musicians are frequently exposed to videos of other musicians playing songs without accompanying tablature or chord diagrams.

The purpose of this project is to develop an algorithm capable of identifying guitar chords from an image and providing the user with the corresponding chord diagram. Rather than relying on audio recognition, this approach utilizes the visual characteristics of the guitarist's fretting hand.

---

## Supported Chords

_Currently, the project focuses on six commonly used chords within the key of C major._

- C Major (Cmaj)
- A Minor (Am)
- E Minor (Em)
- G Major (Gmaj)
- F Major (Fmaj)
- D Minor (Dm)

---

## Digital Image Processing

The image processing algorithm utilizes MATLAB and the Image Processing Toolbox to isolate the fretting hand from the original photograph.

### Processing Pipeline

1. Image acquisition
2. Image cropping and resolution standardization
3. RGB channel separation
4. Color-based intensity transformation
5. Intensity normalization
6. Gaussian smoothing
7. Otsu's thresholding
8. Morphological opening
9. Connected component extraction
10. Processed image generation

### MATLAB Files

- [Main Processing Algorithm](Code/main.m)
- [Experimental Image Processing](Code/testing.m)
- [TIFF Converter](Code/tif_converter.m)
- [Single Image Processing](Code/single_image.m)

---

## Image Processing Analysis

### Grayscale Conversion and Contrast Stretching

![Image](Examples/Grayscale_Comparison.png)

Initially, grayscale conversion, contrast stretching, and Gaussian smoothing were investigated to enhance the visibility of the fretting hand. However, the grayscale intensities of the hand and background were often too similar to accurately isolate the hand.

### Color-Based Image Processing

![Image](Examples/Color_Comparison.png)

To improve the segmentation of the hand, the original RGB image is separated into its individual color channels. The following intensity transformation is applied:

$$
f(x,y)=R(x,y)-\frac{G(x,y)+B(x,y)}{2}
$$

This transformation emphasizes regions containing a greater concentration of red relative to green and blue. The resulting image is normalized and smoothed before thresholding.

### Image Segmentation

![Image](Examples/Binary_Segmentation.png)

Otsu's thresholding method is utilized to automatically determine an intensity threshold and convert the enhanced image into a binary representation.

Although this method isolates a significant portion of the hand, unwanted foreground objects such as guitar strings, frets, and background artifacts may still remain.

### Mathematical Morphology

![Image](Examples/Morphological_Opening.png)

Morphological opening is applied to eliminate unwanted foreground structures while maintaining the overall geometry of the hand.

Disk-shaped structuring elements with radii ranging from one to six pixels were experimentally evaluated. A radius of six pixels was selected based on visual comparisons of the processed sample images.

Connected component extraction is then utilized to retain the largest foreground object, which ideally corresponds to the fretting hand.

### Skeletonization and Reconstruction

![Image](Examples/Skeleton_Comparison.png)

Morphological skeletonization and reconstruction were also investigated as potential methods of representing the hand.

Skeletonization produced a simplified representation but removed important information regarding finger thickness, curvature, and hand geometry. Consequently, the cleaned binary image was selected as the primary representation for the machine learning algorithm.

---

## Dataset

The dataset consists of photographs of six guitar chords taken from relatively consistent camera angles.

The original photographs are categorized into subdirectories corresponding to their respective chords. MATLAB automatically converts and processes the images while maintaining their original filenames and chord classifications.

### Dataset Structure

```text
Code/
    PNG_files/
        Cmaj/
        Am/
        Em/
        Gmaj/
        Fmaj/
        Dm/

    unprocessed_dataset/
        Cmaj/
        Am/
        Em/
        Gmaj/
        Fmaj/
        Dm/

    processed_dataset/
        Cmaj/
        Am/
        Em/
        Gmaj/
        Fmaj/
        Dm/

    sample_images/
    main.m
    testing.m
    tif_converter.m
    single_image.m
```

**Total Images:** TBD

---

## Machine Learning

The processed binary images will be utilized to train a machine learning algorithm capable of distinguishing individual guitar chords.

The proposed classification approach utilizes Histogram of Oriented Gradients (HOG) feature extraction in conjunction with a Support Vector Machine (SVM).

The performance of the classifier will be evaluated using independent testing images, classification accuracy, and a confusion matrix.

_This section will be expanded as the machine learning algorithm develops._

---

## Examples

### C Major

![Original Image](Examples/Cmaj_Original.png)
![Processed Image](Examples/Cmaj_Processed.png)

### A Minor

![Original Image](Examples/Am_Original.png)
![Processed Image](Examples/Am_Processed.png)

### E Minor

![Original Image](Examples/Em_Original.png)
![Processed Image](Examples/Em_Processed.png)

### G Major

![Original Image](Examples/Gmaj_Original.png)
![Processed Image](Examples/Gmaj_Processed.png)

### F Major

![Original Image](Examples/Fmaj_Original.png)
![Processed Image](Examples/Fmaj_Processed.png)

### D Minor

![Original Image](Examples/Dm_Original.png)
![Processed Image](Examples/Dm_Processed.png)

---

## Results

_Classification results will be updated upon completion of the machine learning algorithm._

| Metric | Result |
|---|---|
| Total Dataset Size | TBD |
| Training Images | TBD |
| Testing Images | TBD |
| Classification Accuracy | TBD |

### Confusion Matrix

![Confusion Matrix](Examples/Confusion_Matrix.png)

---

## Sources

_Relevant sources, references, and inspirations will be listed here._

- ECEN 447 Digital Image Processing - Texas A&M University
- Rafael C. Gonzalez and Richard E. Woods - Digital Image Processing
- MATLAB Image Processing Toolbox Documentation
- Mathematical Morphology Lecture Notes
- Additional Machine Learning References (TBD)

---

Stay tuned for more updates!
