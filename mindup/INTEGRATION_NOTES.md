# MindUp – Run

## Backend (../backend)
```bash
cd backend && pip install -r requirements.txt
cp .env.example .env        # set TOKENROUTER_API_KEY
python train_model.py       # only if mindup_stress_model.pkl is missing
uvicorn main:app --host 0.0.0.0 --port 8000
pytest tests                # LLM is mocked in tests
```
Endpoints: `POST /predict`, `POST /generate-analysis`, `POST /chat`.

## Flutter
```bash
flutter create . --project-name mindup --org com.mindup && flutter pub get
flutter run                                   # default base URL http://10.0.2.2:8000 (Android emulator)
flutter run --dart-define=MINDUP_BASE_URL=http://<LAN-IP>:8000   # physical device
flutter run --dart-define=MINDUP_USE_MOCK=true                    # offline UI mode only
```
Android needs `<uses-permission android:name="android.permission.INTERNET"/>`
(and `android:usesCleartextTraffic="true"` for http:// during development).

Scales in `feature_config.dart` follow the training dataset. Stroop RT is sent in seconds
(dataset 1.6–4.5 s); in-app game values may fall outside the training range.
