# Shot Classifier Training

This project ships with `PlaceholderShotClassifier` so the motion pipeline can run before a trained model exists. Replace it with a Core ML model trained from labeled swing windows.

## Data Collection

Capture synchronized accelerometer and gyroscope samples at 50-100Hz from Apple Watch. Label each window as:

- `forehand`
- `backhand`
- `slam`
- `dink`
- `serve`

Keep each recording session tied to metadata: player ID, paddle ID, dominant hand, skill level, and whether the samples came from calibration, drilling, or match play. Do not use raw motion data in social or LLM features; aggregate it into shot events and quality scores first.

## Create ML Workflow

1. Export recordings as CSV files with timestamp, acceleration x/y/z, rotation x/y/z, and label columns.
2. Open Create ML and choose the Motion Classifier or Activity Classification template.
3. Use fixed windows around swing events, starting with 0.8-1.2 seconds and 50% overlap.
4. Split by player, not just by row, so validation measures generalization to unseen swings.
5. Train a baseline model for the five shot classes.
6. Review confusion between dinks and low-power forehands/backhands, then add more labeled examples for the confused classes.
7. Export the `.mlmodel` as `ShotClassifier.mlmodel`.

## Bundling

1. Add `ShotClassifier.mlmodel` to the Watch target.
2. Create a Core ML-backed type conforming to `ShotClassifying`.
3. Convert each rolling `[MotionSample]` window into the feature provider shape expected by the model.
4. Replace `PlaceholderShotClassifier()` in `LiveMatchViewModel` with your Core ML-backed classifier.

## Calibration Mode

At match start, ask the player to perform three to five examples of each shot. Store calibration embeddings or summary thresholds locally on the Watch and apply them as a post-processing layer:

- Adjust confidence thresholds for the player's swing intensity.
- Track dominant-hand orientation.
- Lower false positives during walking, paddle taps, and score entry gestures.

The first production model should log anonymized aggregate confusion metrics, not raw motion streams, unless the user explicitly opts into training data donation.
