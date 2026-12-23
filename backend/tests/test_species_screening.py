from unittest import TestCase
from unittest.mock import Mock, patch

from fastapi import HTTPException
from PIL import Image

from app.schemas.classification import ClassificationResult
from app.services import classification_service as svc


class SpeciesScreeningTests(TestCase):
    def setUp(self):
        self.db = Mock()
        self.enterContext(patch.object(svc.settings, "GUSO_SCREENING_MODE", "combined"))
        for name in ("check_image_eligibility", "screen_species", "predict_quality",
                     "create_classification_record", "create_classification_image"):
            setattr(self, name, self.enterContext(patch.object(svc, name)))
        self.check_image_eligibility.return_value = {"status": "eligible", "margin": 4}
        self.screen_species.return_value = {
            "species_prediction": "KAPPAPHYCUS", "species_confidence": .76,
        }
        self.predict_quality.return_value = {"quality_grade": "Fresh", "quality_confidence": .84}
        self.create_classification_record.return_value.classification_id = 7

    def classify(self):
        return ClassificationResult(**svc.classify_image(
            self.db, Image.new("RGB", (224, 224)), b"test", "test.jpg", "image/jpeg", 1
        ))

    def assert_skipped(self):
        self.predict_quality.assert_not_called()
        self.create_classification_record.assert_not_called()
        self.create_classification_image.assert_not_called()
        self.db.commit.assert_not_called()

    def test_clip_rejects_first(self):
        self.check_image_eligibility.return_value["status"] = "uncertain"
        self.assertEqual(self.classify().eligibility_status, "uncertain")
        self.screen_species.assert_not_called()
        self.assert_skipped()

    def test_other_species_has_no_saveable_result(self):
        self.screen_species.return_value["species_prediction"] = "ULVA"
        result = self.classify()
        self.assertEqual(result.eligibility_status, "other_seaweed")
        self.assertIsNone(result.classification_id)
        self.assertIsNone(result.quality_grade)
        self.assert_skipped()

    def test_failure_never_bypasses_screen(self):
        self.screen_species.side_effect = RuntimeError("missing checkpoint")
        with self.assertLogs(svc.logger, "ERROR"), self.assertRaises(HTTPException) as err:
            self.classify()
        self.assertEqual(err.exception.status_code, 503)
        self.assert_skipped()

    def test_separate_scores(self):
        result = self.classify()
        self.assertEqual(result.confidence, .84)
        self.assertEqual(result.species_confidence, .76)
        self.assertFalse(result.species_verified)
        stored = self.create_classification_record.return_value.analysis_result
        self.assertEqual(stored["species_confidence"], .76)
        self.assertEqual(stored["quality_confidence"], .84)
        self.db.commit.assert_called_once()

    def test_clip_only(self):
        with patch.object(svc.settings, "GUSO_SCREENING_MODE", "clip_only"):
            self.assertEqual(self.classify().quality_grade, "Fresh")
        self.screen_species.assert_not_called()
        self.check_image_eligibility.assert_called_once()

    def test_strong_species_can_resolve_target_uncertainty(self):
        self.check_image_eligibility.return_value.update(
            status="uncertain", target_check={"status": "uncertain"}
        )
        self.assertEqual(self.classify().eligibility_status, "uncertain")
        self.assert_skipped()
        self.screen_species.return_value["species_confidence"] = .99
        self.assertEqual(self.classify().quality_grade, "Fresh")

    def test_split_vote_requires_both_clip_views(self):
        target = dict(full_gap=1.3, center_gap=2, full_other_gap=-.1, center_other_gap=-2)
        self.check_image_eligibility.return_value["target_check"] = target
        self.screen_species.return_value.update(
            species_prediction="CAULERPA LENTILIFERA", species_confidence=.42
        )
        self.assertEqual(self.classify().eligibility_status, "uncertain")
        self.assert_skipped()
        target["center_other_gap"] = 1
        result = self.classify()
        self.assertEqual(result.quality_grade, "Fresh")
        self.assertFalse(result.species_verified)

    def test_clip_only_preserves_uncertain_target(self):
        self.check_image_eligibility.return_value.update(
            status="uncertain", target_check={"status": "uncertain"}
        )
        with patch.object(svc.settings, "GUSO_SCREENING_MODE", "clip_only"):
            self.assertEqual(self.classify().eligibility_status, "uncertain")
        self.screen_species.assert_not_called()
        self.assert_skipped()
