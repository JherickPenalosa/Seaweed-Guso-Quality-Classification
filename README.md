<p align="center">
  <img src="frontend/assets/images/carousel/carousel_1.jpg" width="100%" alt="gUSo — Guided Utility for Seaweed Observation">
</p>

# Seaweed (Guso) Quality Classification Using Mobile Image Processing

**Know your guso. Understand its quality.** gUSo helps seaweed farmers, traders, and quality inspectors review the visible condition of harvested *Kappaphycus* from a photo. Take a picture on Android or upload one on the web, review the predicted grade, and save the assessment to your account.

<p align="center">
  <a href="#system-preview">Preview</a> ·
  <a href="#how-it-works">How it works</a> ·
  <a href="#reading-a-result">Reading a result</a> ·
  <a href="#architecture">Architecture</a> ·
  <a href="#local-setup">Local setup</a> ·
  <a href="#testing">Testing</a>
</p>

## System preview

<table>
  <tr>
    <th width="76%">Web · Review an assessment</th>
    <th width="24%">Android · Capture a photo</th>
  </tr>
  <tr>
    <td valign="middle"><img src="frontend/assets/images/landing/web-result.png" width="100%" alt="Web dashboard showing the uploaded guso, a Fresh grade, 82.01% model confidence, and saved records"></td>
    <td valign="middle"><img src="frontend/assets/images/landing/mobile-upload.png" width="100%" alt="Android Classify screen with camera and gallery options"></td>
  </tr>
</table>

Both apps support light and dark themes. The **Seaweed Guide** lets you search by common or scientific name and explore identification features, habitat, and uses in English, Filipino, or Bisaya. The guide covers several seaweeds. Quality grading is specific to guso.

## How it works

1. **Choose a photo.** Use an evenly lit, focused JPG or PNG. Fill the frame with guso and keep the background simple.
2. **Check the subject.** The default screening process combines CLIP and MobileNetV3 Small. If the photo cannot be verified, the app explains why and lets you choose another. No grade or savable record is created.
3. **Review the grade.** MobileNetV3 Large predicts **Fresh**, **Regular**, or **Poor**. The report also shows color distribution, texture, and photo quality.
4. **Save or continue.** Choose **Save result** to keep the photo and assessment in History. Open a saved record to revisit the report, or choose another photo to start again.

## Reading a result

The web example above shows **Fresh** with **82.01% model confidence**. That number describes the model's confidence in its grade. It does not mean the sample is 82.01% fresh or that the model is 82.01% accurate overall.

| Report field | What it tells you |
| --- | --- |
| Quality grade | The model's prediction from visible features in the submitted photo. |
| Color distribution | The share of each detected color among analyzed colored pixels. Background objects can affect the chart. |
| Texture and photo statistics | Image detail, brightness, contrast, sharpness, and resolution. These help you judge whether a clearer photo would be useful. |

> [!IMPORTANT]
> Screening can accept an unsuitable photo or reject a valid one. It cannot establish species identity. Use the result alongside physical inspection. A photo alone cannot establish food safety.

## Architecture

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?logo=python&logoColor=white)
![FastAPI](https://img.shields.io/badge/FastAPI-00796B?logo=fastapi&logoColor=white)
![PyTorch](https://img.shields.io/badge/PyTorch-B63B20?logo=pytorch&logoColor=white)
![OpenCV](https://img.shields.io/badge/OpenCV-5742A5?logo=opencv&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?logo=postgresql&logoColor=white)

```mermaid
flowchart TD
    Web[Flutter Web] --> API[FastAPI]
    Phone[Flutter Android] --> API
    API --> Screen[Photo screening]
    Screen -->|Accepted| Grade[Quality prediction]
    Screen -->|Unverified| Retry[Request another photo]
    Grade --> Report[Grade and image measurements]
    Report -->|Save result| DB[(PostgreSQL)]
    API <-->|Accounts and history| DB
```

| Directory | Where to start |
| --- | --- |
| [frontend](frontend/) | Flutter web app, public landing pages, authentication, and dashboard |
| [mobile](mobile/) | Flutter Android app, camera and gallery integration, and mobile screens |
| [backend/app](backend/app/) | [FastAPI entry point](backend/app/main.py), [API routes](backend/app/api/router.py), [database models](backend/app/database/models.py), and [classification pipeline](backend/app/services/classification_service.py) |
| [training](training/) | Dataset preparation, [quality training](training/train_quality.py), [species training](training/train_species.py), and [evaluation](training/evaluate.py) |

## Local setup

Use **Python 3.11**, PostgreSQL, and a Flutter SDK with Dart compatible with `^3.13.4`. Install Chrome for web development and Android SDK Platform Tools for USB testing. The backend commands below use Bash on Linux or WSL. Run each client in a separate terminal from the repository root.

### 1. Prepare the backend

```bash
git clone https://github.com/JherickPenalosa/Seaweed-Guso-Quality-Classification.git
cd Seaweed-Guso-Quality-Classification/backend
python3.11 -m venv ~/.venvs/guso
source ~/.venvs/guso/bin/activate
python -m pip install -r requirements.txt
```

Create a PostgreSQL development database and a role with permission to create tables in it. Create a private `backend/.env` file using your own connection details and a unique secret. Keep credentials out of Git.

```dotenv
DATABASE_URL=postgresql+psycopg2://USER:PASSWORD@localhost:5432/guso
JWT_SECRET_KEY=REPLACE_WITH_A_RANDOM_SECRET_OF_AT_LEAST_32_BYTES
GUSO_SCREENING_MODE=combined
```

Generate a secret locally with `python -c "import secrets; print(secrets.token_hex(32))"`. If PostgreSQL runs on a different host, use its address as seen from the backend.

<details>
<summary>Account verification and recovery configuration</summary>

For real code delivery, configure the providers used by your deployment in the same private environment file. The default integrations are [Brevo for email](backend/app/services/email_service.py) and [Semaphore for SMS](backend/app/services/sms_service.py).

| Channel | Environment variables |
| --- | --- |
| Email | `BREVO_API_KEY`, `BREVO_SENDER_EMAIL` |
| SMS | `SEMAPHORE_API_KEY`, `SEMAPHORE_SENDER_NAME` |

Use sender identities authorized by the providers. A successful API health check does not verify code delivery.

</details>

### 2. Initialize and start FastAPI

For a **new, empty development database**, run the following from `backend/` to create the tables defined by SQLAlchemy. This repository does not include a migration history. Existing databases need a separate schema review.

```bash
python -c "from app.database import models; from app.database.database import Base, engine; Base.metadata.create_all(engine)"
```

Start the server and leave the terminal open.

```bash
python -m uvicorn app.main:app --host 127.0.0.1 --port 8000 --reload
```

Open [API health](http://127.0.0.1:8000/health/) and [interactive API docs](http://127.0.0.1:8000/docs). The health endpoint confirms the server is reachable. To check inference, sign in and classify a clear guso photo.

<details>
<summary>Model files and first-run requirements</summary>

The default pipeline uses these paths relative to `backend/`.

- `model_archive/species_mobilenetv3_best.pth` for the species screening signal
- `app/ml/weights/quality_mobilenetv3_final.pth` for the three quality grades
- `openai/clip-vit-base-patch32` through Transformers for image screening

The first screening request needs access to the CLIP model files or a populated local cache. If classification returns HTTP 503, check the server logs, model files, and PyTorch installation. A service failure gives no evidence about the quality of the photo.

</details>

### 3. Run the clients

**Web**

```bash
cd frontend
flutter pub get
flutter run -d chrome
```

**Android over USB** — Enable USB debugging, authorize the computer on the phone, and run these commands on the computer connected to the phone. The example assumes one connected Android device and `adb` on your PATH.

```bash
cd mobile
flutter pub get
adb devices
adb reverse tcp:8000 tcp:8000
flutter run -d DEVICE_ID
```

Replace `DEVICE_ID` with the identifier from `adb devices`. Both clients default to `http://127.0.0.1:8000`. If the phone loses access after reconnecting, check `adb reverse --list` and repeat the reverse command. For a separately hosted API, pass `--dart-define=GUSO_API_BASE_URL=https://your-api.example` to `flutter run`.

## Testing

Run these checks from the repository root after installing dependencies. Activate the Python environment for backend tests.

```bash
(cd frontend && flutter test)
(cd mobile && flutter test)
(cd backend && python -m unittest discover -s tests)
```

These tests cover application behavior. To evaluate grade accuracy, use independently labeled guso photos and report results for each grade. The [screening audit](backend/tools/audit_screening.py) checks photo acceptance separately and requires local validation data.

[Back to top](#seaweed-guso-quality-classification-using-mobile-image-processing)
