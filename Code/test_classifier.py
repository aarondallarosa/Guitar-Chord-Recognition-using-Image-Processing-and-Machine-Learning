# This file independently tests the trained guitar chord classifier on an independent dataset

from pathlib import Path
import numpy as np
import joblib
import matplotlib.pyplot as plt

from sklearn.metrics import (
    accuracy_score,
    classification_report,
    ConfusionMatrixDisplay
)

from chord_classifier import extract_features

# Define directories
BASE = Path(__file__).resolve().parent
dataset = BASE / 'test_processed_dataset'

chords = ['Am', 'Cmaj', 'Dm', 'Em', 'Fmaj', 'Gmaj']

# Load trained ML model
saved = joblib.load(BASE / 'ml_results' / 'chord_model.joblib')

model = saved['model']
mode = saved['mode']

actual = []
predicted = []

# Process independent test images
for chord in chords:

    inputFolder = dataset / chord

    files = sorted(inputFolder.glob('*_processed.tif'))

    for filename in files:

        # Extract image features
        features = extract_features(filename)[mode]

        # Predict chord
        prediction = model.predict(
            features.reshape(1, -1)
        )[0]

        actual.append(chord)
        predicted.append(prediction)

# Calculate overall classification accuracy
accuracy = accuracy_score(actual, predicted)

print(f'Test images: {len(actual)}')
print(f'Classifier: {mode}')
print(f'Test accuracy: {accuracy:.2%}')

# Display classification statistics
print(classification_report(
    actual,
    predicted,
    labels=chords,
    zero_division=0
))

# Display confusion matrix
ConfusionMatrixDisplay.from_predictions(
    actual,
    predicted,
    labels=chords,
    cmap='Blues'
)

plt.title('Independent Test Dataset')
plt.tight_layout()
plt.savefig(
    BASE / 'ml_results' / 'test_confusion_matrix.png',
    dpi=300
)

plt.title('Independent Test Dataset')
plt.tight_layout()

# Save confusion matrix
plt.savefig(
    BASE / 'ml_results' / 'test_confusion_matrix.png',
    dpi=300
)

# Close figure
plt.close()

print('Independent testing complete!')