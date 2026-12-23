"""Compare screening options offline. No database writes or weight changes.

Run from backend with python -m tools.audit_screening.
"""
import hashlib
import logging
from collections import Counter
from pathlib import Path

import torch
from PIL import Image

from app.ml.species_screen import TARGET, screen_species
from app.services import classification_service as svc

ROOT = Path(__file__).resolve().parents[2]


def views(image):
    w, h = image.size
    x, y = int(w * .15), int(h * .15)
    return image, image.crop((x, y, max(x + 1, int(w * .85)), max(y + 1, int(h * .85))))


def decision(full, center):
    a = len(svc.PROMPTS)
    b = a + len(svc.SUBJECT_PROMPTS)
    status, _ = svc._decide_eligibility(svc._family_scores(full[:a]))
    subjects = [svc._subject_scores(view[a:b]) for view in (full, center)]
    margins = [s["seaweed_subject"] - s["other_subject"] for s in subjects]
    target = [svc._target_species_scores(view[b:]) for view in (full, center)]
    lato = [s["target_guso"] - s["lato_caulerpa"] for s in target]
    other = [s["target_guso"] - s["other_seaweed_types"] for s in target]
    passed = status == "eligible" and svc._passes_subject_guard(*margins) and svc._passes_guso_guard(*lato, *other)
    return passed, status == "eligible" and svc._passes_subject_guard(*margins), dict(full_gap=lato[0], center_gap=lato[1], full_other_gap=other[0], center_other_gap=other[1])


@torch.inference_mode()
def main():
    torch.set_num_threads(min(4, torch.get_num_threads()))
    logging.getLogger(svc.__name__).setLevel(logging.ERROR)
    processor, clip = svc._load_checker()
    prompts = [text for group in (svc.PROMPTS, svc.SUBJECT_PROMPTS, svc.TARGET_SPECIES_PROMPTS) for _, text in group]
    folder = ROOT / "dataset/species/validation"
    files = sorted(p for p in folder.glob("*/*") if p.suffix.lower() in {".jpg", ".jpeg", ".png"})
    if not files:
        raise FileNotFoundError(folder)
    counts = {}
    guide = sorted((ROOT / "frontend/assets/images/seaweeds").glob("*"))
    print("Counts: total, CLIP only, revised, species alone, combined", flush=True)
    seen = {}
    unique = Counter()
    for paths in (guide, files):
        for start in range(0, len(paths), 8):
            batch = paths[start:start + 8]
            images = [Image.open(p).convert("RGB") for p in batch]
            inputs = processor(text=prompts, images=[v for im in images for v in views(im)], padding=True, return_tensors="pt")
            logits = clip(**inputs).logits_per_image.tolist()
            for i, path in enumerate(batch):
                passed, subject, target = decision(*logits[2*i:2*i+2])
                scores = screen_species(images[i])
                species = scores["species_prediction"]
                match = species == TARGET
                revised = subject and svc._combined_status(
                    "eligible" if passed else "uncertain", target, scores
                ) == "eligible"
                if paths is guide:
                    actual = svc.check_image_eligibility(images[i])["status"] == "eligible"
                    if actual != passed:
                        raise ValueError(f"Batch mismatch: {path.name}")
                    print(path.name, passed, species, revised, flush=True)
                    continue
                row = counts.setdefault(path.parent.name, Counter())
                row.update(total=1, current=int(passed), revised=int(revised),
                           species=int(match), combined=int(passed and match))
                digest = hashlib.sha256(path.read_bytes()).digest()
                if digest in seen:
                    if seen[digest] != path.parent.name:
                        raise ValueError("Identical validation files have conflicting labels")
                    continue
                seen[digest] = path.parent.name
                if path.parent.name != TARGET:
                    unique.update(total=1, revised=int(revised), current=int(passed), combined=int(passed and match))
            if paths is files and (start // 8 % 5 == 0 or start + len(batch) == len(paths)):
                print(start + len(batch), flush=True)
    for label, row in sorted(counts.items()):
        print(label, dict(row))
    print("Unique non-target images:", dict(unique))


if __name__ == "__main__":
    main()
