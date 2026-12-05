# This file classifies a single processed guitar chord image

from pathlib import Path
import joblib

from chord_classifier import extract_features

# Define base directory
BASE = Path(__file__).resolve().parent

# Extract processed image
filename = Path(r'C:\Users\walti\OneDrive\Desktop\TAMU\Fall 26\ECEN 447\Final Project\sample_images\f_chord_processed.tif')

# Load trained ML model
saved = joblib.load(BASE / 'ml_results' / 'chord_model.joblib')

model = saved['model']
mode = saved['mode']

# Extract image features
features = extract_features(filename)[mode]

# Predict guitar chord
prediction = model.predict(features.reshape(1, -1))[0]

# Display classification results
print(f'Predicted Chord: {prediction}')