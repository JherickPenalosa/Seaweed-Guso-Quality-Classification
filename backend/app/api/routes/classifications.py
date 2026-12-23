
"""Authenticated gUSo classification and explicit-save endpoints."""

import logging
from io import BytesIO
from time import perf_counter
from uuid import uuid4

from fastapi import APIRouter, Depends, File, HTTPException, UploadFile
from PIL import Image
from sqlalchemy.exc import SQLAlchemyError
from sqlalchemy.orm import Session

from app.core.auth_dependencies import get_current_user
from app.database.database import get_db
from app.database.models import ClassificationRecord, User
from app.schemas.classification import ClassificationResponse

# Keep authentication, saved records and other routes available if the
# native inference runtime cannot load. Never substitute a predicted grade.
try:
    import torch  # noqa: F401 - check native runtime before importing the model
except (ImportError, OSError) as exc:
    logging.getLogger(__name__).warning("PyTorch unavailable. Classification disabled: %s", exc)
    classify_image = None
else:
    from app.services.classification_service import classify_image


logger = logging.getLogger("uvicorn.error.guso.classification")

router = APIRouter(
    prefix="/classifications",
    tags=["Classification"],
)


# =====================================================
# CLASSIFICATION ENDPOINT
# =====================================================

@router.post("/", response_model=ClassificationResponse)
async def classify_uploaded_image(
    file: UploadFile = File(...),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Classify an image and associate its record with its owner."""
    request_id = uuid4().hex[:8]
    started = perf_counter()
    logger.info("gUSo [%s] Classification started", request_id)
    try:
        response = await _process_upload(file, db, current_user)
    except HTTPException as exc:
        logger.warning(
            "gUSo [%s] Classification stopped | HTTP %d | %.2fs",
            request_id, exc.status_code, perf_counter() - started,
        )
        raise
    except Exception:
        logger.error(
            "gUSo [%s] Classification failed | %.2fs",
            request_id, perf_counter() - started,
        )
        raise

    result = response["result"]
    species = result.get("species_prediction")
    species_score = result.get("species_confidence")
    screening = (
        f"{species} (model score {species_score:.2%})"
        if species_score is not None else "skipped"
    )
    grade = result.get("quality_grade")
    confidence = result.get("quality_confidence")
    summary = (
        f"{grade} (model score {confidence:.4%})"
        if grade and confidence is not None else "skipped"
    )
    logger.info(
        "gUSo [%s] Screening=%s | Quality=%s | Species screen=%s | %.2fs",
        request_id, result.get("eligibility_status"), summary, screening, perf_counter() - started,
    )
    return response


async def _process_upload(file: UploadFile, db: Session, current_user: User):

    # Check allowed image types.
    allowed_types = [
        "image/jpeg",
        "image/png",
    ]

    if file.content_type not in allowed_types:
        raise HTTPException(
            status_code=400,
            detail="Only JPG and PNG images are allowed.",
        )

    # Read image bytes.
    image_bytes = await file.read()

    # Open and validate the uploaded image.
    try:
        image = Image.open(
            BytesIO(image_bytes)
        ).convert("RGB")

    except Exception as exc:
        raise HTTPException(
            status_code=400,
            detail="Invalid image.",
        ) from exc

    if classify_image is None:
        raise HTTPException(
            status_code=503,
            detail="Image classification is unavailable. The server could not load the AI model runtime.",
        )

    # Classify image and associate it with the
    # currently authenticated user.
    #
    # The record is initially stored as is_saved=False.
    result = classify_image(
        db=db,
        image=image,
        image_bytes=image_bytes,
        file_name=file.filename or "upload",
        mime_type=file.content_type,
        user_id=current_user.user_id,
    )

    return {
        "filename": file.filename or "upload",
        "result": result,
    }


# =====================================================
# SAVE CLASSIFICATION ENDPOINT
# =====================================================

@router.post("/{classification_id}/save")
def save_classification(
    classification_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """
    Save a classification only when it belongs
    to the currently authenticated user.
    """

    # Find classification belonging to this user.
    record = (
        db.query(ClassificationRecord)
        .filter(
            ClassificationRecord.classification_id
            == classification_id,

            ClassificationRecord.user_id
            == current_user.user_id,
        )
        .first()
    )

    # Record not found or belongs to another user.
    if record is None:
        raise HTTPException(
            status_code=404,
            detail="Classification not found.",
        )

    # Mark as saved without creating duplicates.
    if not record.is_saved:
        record.is_saved = True
        db.commit()

    return {
        "message": "Classification saved successfully.",
        "classification_id": record.classification_id,
        "is_saved": True,
    }


# =====================================================
# DELETE SAVED CLASSIFICATION ENDPOINT
# =====================================================

@router.delete("/{classification_id}")
def delete_saved_classification(
    classification_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Permanently delete a saved classification owned by this user.

    Delete the associated original image before the classification record
    so database foreign-key constraints remain satisfied.
    """
    record = (
        db.query(ClassificationRecord)
        .filter(
            ClassificationRecord.classification_id == classification_id,
            ClassificationRecord.user_id == current_user.user_id,
            ClassificationRecord.is_saved.is_(True),
        )
        .first()
    )

    # Do not disclose whether an inaccessible classification exists.
    if record is None:
        raise HTTPException(
            status_code=404,
            detail="Saved classification not found.",
        )

    try:
        # The current ClassificationRecord model has a one-to-one image
        # relationship. Delete its image first to satisfy the foreign key.
        if record.image is not None:
            db.delete(record.image)
            db.flush()

        db.delete(record)
        db.commit()
    except SQLAlchemyError as exc:
        db.rollback()
        raise HTTPException(
            status_code=500,
            detail="Unable to delete the saved classification.",
        ) from exc

    return {
        "message": "Classification deleted successfully.",
        "classification_id": classification_id,
        "deleted": True,
    }
