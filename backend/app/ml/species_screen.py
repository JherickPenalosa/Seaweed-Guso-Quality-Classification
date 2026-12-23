"""Seven-class screening for the quality pipeline, not species verification."""

from functools import lru_cache
from pathlib import Path

import torch
from PIL import Image

from app.ml.model_loader import DEVICE, load_species_checkpoint
from app.ml.quality_predictor import quality_transform

CHECKPOINT = Path(__file__).resolve().parents[2] / "model_archive/species_mobilenetv3_best.pth"
TARGET = "KAPPAPHYCUS"


@lru_cache(maxsize=1)
def screening_model():
    model, metadata = load_species_checkpoint(CHECKPOINT)
    labels = metadata["classes"]
    if len(labels) != 7 or TARGET not in labels or metadata["image_size"] != 224:
        raise ValueError("Unexpected species screening checkpoint metadata")
    return model, labels


@torch.inference_mode()
def screen_species(image: Image.Image) -> dict:
    model, labels = screening_model()
    # Both training validation pipelines use 224x224 and ImageNet normalization.
    tensor = quality_transform(image.convert("RGB")).unsqueeze(0).to(DEVICE)
    logits = model(tensor)
    if logits.shape != (1, len(labels)) or not torch.isfinite(logits).all():
        raise ValueError("Invalid species model output")
    scores = logits.softmax(dim=1)[0]
    label = labels[scores.argmax().item()]
    return {
        "species_prediction": label,
        "species_confidence": scores.max().item(),
    }
