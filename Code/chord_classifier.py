# This file tests and trains the guitar chord classifier using a dataset of processed images

from pathlib import Path
import argparse
import numpy as np
from PIL import Image
from sklearn.svm import SVC
from sklearn.model_selection import StratifiedKFold, cross_val_predict
from sklearn.metrics import accuracy_score, classification_report, confusion_matrix
import joblib
import matplotlib.pyplot as plt

BASE = Path(__file__).resolve().parent
CHORDS = ['Am', 'Cmaj', 'Dm', 'Em', 'Fmaj', 'Gmaj']
MODES = ['hand', 'combined', 'weighted']

def gradient_features(image):
    # HOG-style feature extraction: local gradient orientation histograms
    gy, gx = np.gradient(image)
    angle = (np.arctan2(gy, gx) % np.pi) * 9 / np.pi
    magnitude = np.hypot(gx, gy)
    bins = np.minimum(angle.astype(int), 8)
    hist = np.array([
        [np.bincount(bins[i:i+8, j:j+8].ravel(),
                     weights=magnitude[i:i+8, j:j+8].ravel(),
                     minlength=9)
         for j in range(0, 64, 8)]
        for i in range(0, 64, 8)])
    blocks = [hist[i:i+2, j:j+2].ravel()
              for i in range(7) for j in range(7)]
    return np.concatenate([v / (np.linalg.norm(v) + 1e-6)
                           for v in blocks])

def extract_features(filename):
    # Read MATLAB's three-intensity processed TIFF
    with Image.open(filename) as img:
        image = np.array(img.convert('L'))
    if not set(np.unique(image)).issubset({0, 128, 255}):
        raise ValueError(f'Expected intensities 0, 128, 255: {filename}')

    hand = image == 255
    fretboard = image == 128

    # Center all representations around the same hand bounding box
    ys, xs = np.where(hand)
    if not len(xs):
        raise ValueError(f'No hand detected: {filename}')

    cx = (xs.min() + xs.max()) / 2
    cy = (ys.min() + ys.max()) / 2
    side = int(np.ceil((max(np.ptp(xs), np.ptp(ys)) + 1) * 1.45))
    x0, y0 = round(cx - side / 2), round(cy - side / 2)

    def standardize(arr):
        img = Image.fromarray(arr).crop((x0, y0, x0 + side, y0 + side))
        return np.asarray(img.resize((64, 64), Image.Resampling.NEAREST)) / 255.0

    hand_features = gradient_features(standardize(hand.astype(np.uint8) * 255))
    board_features = gradient_features(standardize(fretboard.astype(np.uint8) * 255))
    combined_features = gradient_features(standardize(image))

    return {
        'hand': hand_features,
        'combined': combined_features,
        'weighted': np.concatenate([hand_features, 0.25 * board_features])
    }

def train(dataset, output, mode):
    X = {name: [] for name in MODES}
    y = []
    for chord in CHORDS:
        files = sorted((dataset / chord).glob('*_processed.tif'))
        if len(files) < 5:
            raise ValueError(f'Need at least five processed images for {chord}')
        print(f'{chord}: {len(files)} images')
        for filename in files:
            features = extract_features(filename)
            for name in MODES:
                X[name].append(features[name])
            y.append(chord)

    y = np.array(y)
    cv = list(StratifiedKFold(n_splits=5, shuffle=True,
                              random_state=42).split(X['hand'], y))
    output.mkdir(parents=True, exist_ok=True)
    fig, axes = plt.subplots(1, 3, figsize=(15, 5))
    reports = []
    for ax, name in zip(axes, MODES):
        # Evaluate the same fixed model on the same five splits
        model = SVC(kernel='rbf', C=1, gamma='scale')
        features = np.array(X[name])
        predictions = cross_val_predict(model, features, y, cv=cv)
        accuracy = accuracy_score(y, predictions)
        matrix = confusion_matrix(y, predictions, labels=CHORDS)
        report = classification_report(y, predictions, labels=CHORDS,
                                       zero_division=0)
        summary = f'{name}: {accuracy:.2%} ({sum(predictions == y)}/{len(y)})'
        print('\n' + summary + '\n' + report)
        reports.append(summary + '\n' + report)
        np.savetxt(output / f'{name}_confusion.csv', matrix, fmt='%d',
                   delimiter=',', header=','.join(CHORDS), comments='')
        ax.imshow(matrix, cmap='Blues', vmin=0, vmax=max(1, matrix.max()))
        ax.set_xticks(range(len(CHORDS)), CHORDS, rotation=45)
        ax.set_yticks(range(len(CHORDS)), CHORDS)
        ax.set_xlabel('Predicted chord')
        ax.set_ylabel('Actual chord')
        ax.set_title(f'{name}: {accuracy:.1%}')
        for i in range(len(CHORDS)):
            for j in range(len(CHORDS)):
                ax.text(j, i, str(matrix[i, j]), ha='center', va='center',
                        color='white' if matrix[i, j] > matrix.max()/2 else 'black')

        # Fit the selected deployment model on all available images
        if name == mode:
            model.fit(features, y)
            joblib.dump({'model': model, 'mode': mode}, output / 'chord_model.joblib')

    fig.tight_layout()
    fig.savefig(output / 'confusion_matrices.png', dpi=180)
    plt.close(fig)
    (output / 'classification_results.txt').write_text('\n\n'.join(reports), encoding='utf-8')
    print(f'\nSaved results and {mode} model to {output}')

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--dataset', type=Path, default=BASE / 'processed_dataset')
    parser.add_argument('--output', type=Path, default=BASE / 'ml_results')
    parser.add_argument('--mode', choices=MODES, default='weighted')
    parser.add_argument('--predict', type=Path, help='A new processed TIFF image')
    args = parser.parse_args()

    if args.predict:
        # Only load model files you created or trust
        saved = joblib.load(args.output / 'chord_model.joblib')
        features = extract_features(args.predict)[saved['mode']]
        prediction = saved['model'].predict(features.reshape(1, -1))[0]
        print(f'Predicted chord: {prediction}')
    else:
        train(args.dataset, args.output, args.mode)

if __name__ == '__main__':
    main()
