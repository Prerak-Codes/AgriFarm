# Live IoT Crop Prediction System - Complete Guide

## 🚀 System Architecture

```
┌─────────────────────┐
│  IoT Sensors        │
│ (DHT22, Soil, LDR)  │
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│   Send POST Data    │
│  Every 60 seconds   │
└──────────┬──────────┘
           │
           ▼
┌─────────────────────────────────────┐
│ Django Endpoint:                    │
│ /api/receive-sensor-data/           │
│ (Validates & Saves to Firebase)     │
└──────────┬──────────────────────────┘
           │
           ▼
┌─────────────────────┐
│  Firebase Database  │
│   Real-time Store   │
└──────────┬──────────┘
           │
           ▼
┌─────────────────────────────────────┐
│ Web Interface:                      │
│ /firebase-predict/                  │
│ - Auto-fetches latest Firebase data │
│ - Auto-predicts every 10 seconds    │
│ - Shows farming methods & irrigation│
│ - NO MANUAL INPUT NEEDED            │
└─────────────────────────────────────┘
```

## 📡 How It Works

### 1. IoT Device Sends Data
IoT device (ESP8266/Arduino/Raspberry Pi) sends sensor readings every 60 seconds:

```bash
POST http://your-server.com/predict/api/receive-sensor-data/
Content-Type: application/json

{
  "sensor_id": "sensor_1",
  "temperature": 25.5,
  "humidity": 60,
  "soil_moisture": 45,
  "light_intensity": 800,
  "ph": 7.2
}
```

### 2. Data Saved to Firebase
Django receives the POST request and automatically:
- Validates the data
- Makes ML prediction
- Saves to Firebase Realtime Database
- Returns prediction confidence

### 3. Web Interface Auto-Updates
When user opens `/firebase-predict/`:
- **Automatically fetches** latest sensor data from Firebase
- **Auto-refreshes** every 10 seconds
- **Auto-predicts** crop based on current conditions
- **Displays** farming methods, irrigation techniques, and warnings
- **No manual data entry required** ✓

## 🔗 API Endpoints

### Receive Sensor Data (POST)
```
POST /predict/api/receive-sensor-data/
```
Body:
```json
{
  "sensor_id": "sensor_1",
  "temperature": 25.5,
  "humidity": 60,
  "soil_moisture": 45,
  "light_intensity": 800,
  "ph": 7.2
}
```

Response:
```json
{
  "status": "success",
  "message": "Sensor data received and processed",
  "sensor_id": "sensor_1",
  "predicted_crop": "Rice",
  "confidence": 0.95
}
```

### Get Live Prediction (GET)
```
GET /predict/api/live-prediction/
```

Response:
```json
{
  "status": "success",
  "sensor_id": "sensor_1",
  "sensor_data": {
    "temperature": 25.5,
    "humidity": 60,
    "soil_moisture": 45,
    "light_intensity": 800,
    "ph": 7.2
  },
  "prediction": {
    "crop": "Rice",
    "confidence": 0.95
  }
}
```

### Get Sensor Readings (GET)
```
GET /predict/api/sensor/<sensor_id>/readings/
```

### Web Interface (GET)
```
GET /predict/firebase-predict/
```
- Automatically displays latest data
- Auto-refreshes every 10 seconds
- Shows crop prediction + farming advice

## 🎯 Key Features

✅ **Zero Manual Input** - Data flows automatically from IoT to Firebase to predictions
✅ **Real-time Updates** - Page refreshes every 10 seconds
✅ **Live Indicator** - Shows when system is actively receiving data
✅ **Automatic Predictions** - ML model predicts crop instantly
✅ **Complete Recommendations** - Shows:
  - Recommended crop
  - Farming methods
  - Irrigation techniques (सिंचाई)
  - What to avoid
✅ **Downloadable Reports** - Export recommendations as text file

## 🔧 Setup Steps

### Step 1: Configure Firebase
1. Get `serviceAccountKey.json` from Firebase Console
2. Place in project root
3. Update `firebase_config.py`:
```python
'databaseURL': 'https://your-project.firebaseio.com',
'storageBucket': 'your-project.appspot.com'
```

### Step 2: Install Dependencies
```bash
pip install -r firebase_requirements.txt
```

### Step 3: Deploy IoT Code
Update `IoT_Device_Code.py` with:
- Your server URL
- Sensor GPIO/pin assignments
- Update interval (default: 60 seconds)

### Step 4: Train Model (Optional)
If retraining with Firebase data:
```bash
python ml_model/train_model_firebase.py
```

### Step 5: Start Django
```bash
python manage.py runserver
```

### Step 6: Access Web Interface
Navigate to: `http://localhost:8000/predict/firebase-predict/`

## 📊 Firebase Database Structure

```
sensor_data/
  sensor_1/
    temperature: 25.5
    humidity: 60
    soil_moisture: 45
    light_intensity: 800
    ph: 7.2
    timestamp: 1234567890
  sensor_2/
    temperature: 28.3
    humidity: 55
    soil_moisture: 50
    light_intensity: 850
    ph: 7.0
    timestamp: 1234567900
```

## 🚨 Troubleshooting

**Q: No sensor data appearing?**
- Check IoT device is sending POST requests to correct endpoint
- Verify Firebase credentials (serviceAccountKey.json)
- Check Django logs: `python manage.py runserver`
- Test with curl:
```bash
curl -X POST http://localhost:8000/predict/api/receive-sensor-data/ \
  -H "Content-Type: application/json" \
  -d '{"sensor_id":"sensor_1","temperature":25.5,"humidity":60,"soil_moisture":45,"light_intensity":800,"ph":7.2}'
```

**Q: Predictions not showing?**
- Ensure `crop_model.pkl` and `scaler.pkl` exist in `ml_model/`
- Check Django logs for import errors
- Train model first: `python ml_model/train_model_firebase.py`

**Q: Firebase connection fails?**
- Verify serviceAccountKey.json in project root
- Check database URL format
- Ensure database rules allow read/write

## 📱 Mobile Responsive
- ✅ Fully responsive design
- ✅ Auto-adjusts to mobile screens
- ✅ Touch-friendly buttons
- ✅ Works on tablets and phones

## 🎬 Demo Flow

1. **IoT sensor sends data** → POST /api/receive-sensor-data/
2. **Django validates & predicts** → Saves to Firebase
3. **User opens web interface** → http://localhost:8000/predict/firebase-predict/
4. **System auto-fetches from Firebase** → Shows latest sensor readings
5. **Auto-prediction runs** → Displays crop recommendation
6. **Auto-refresh every 10 seconds** → Always shows latest data

## 📞 Support

For issues or questions:
- Check IoT_Device_Code.py for device setup
- Review IOT_FIREBASE_SETUP_GUIDE.md for detailed Firebase setup
- Check firebase_config.py for Firebase credentials

---

**Summary:** No more manual data entry! Just connect your IoT sensors, and the system automatically:
1. Receives data from Firebase
2. Makes predictions
3. Updates the web interface every 10 seconds
4. Shows farming recommendations

Everything is automatic! 🌾🚀
