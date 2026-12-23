from io import BytesIO
from types import SimpleNamespace
from unittest import IsolatedAsyncioTestCase
from unittest.mock import Mock, patch

from fastapi import HTTPException, UploadFile
from PIL import Image
from starlette.datastructures import Headers

from app.api.routes import classifications as routes


class ClassificationLoggingTests(IsolatedAsyncioTestCase):
    async def upload(self, payload=None):
        stream = BytesIO()
        if payload is None:
            Image.new("RGB", (4, 4)).save(stream, "PNG")
        else:
            stream.write(payload)
        stream.seek(0)
        file = UploadFile(stream, filename="private.png",
                          headers=Headers({"content-type": "image/png"}))
        return await routes.classify_uploaded_image(file, Mock(), SimpleNamespace(user_id=1))

    async def test_result_logs_and_response(self):
        for status, grade, confidence, expected in [
            ("eligible", "Fresh", 0.999996, "Fresh (model score 99.9996%)"),
            ("uncertain", None, None, "skipped"),
            ("not_seaweed", None, None, "skipped"),
        ]:
            result = dict(eligibility_status=status, quality_grade=grade,
                          quality_confidence=confidence)
            with patch.object(routes, "classify_image", return_value=result) as model:
                with self.assertLogs(routes.logger, level="INFO") as logs:
                    response = await self.upload()
                self.assertIs(response["result"], result)
                model.assert_called_once()
                self.assertIn("Classification started", logs.output[0])
                self.assertIn(f"Screening={status} | Quality={expected}", logs.output[-1])
                self.assertNotIn("private.png", str(logs.output))

    async def test_bad_upload_does_not_run_model(self):
        with patch.object(routes, "classify_image") as model:
            with self.assertLogs(routes.logger, level="INFO") as logs:
                with self.assertRaises(HTTPException) as error:
                    await self.upload(b"invalid")
            self.assertEqual(error.exception.status_code, 400)
            self.assertIn("HTTP 400", logs.output[-1])
            model.assert_not_called()
