# 📋 IoT Data Flow - Complete Reference

## System Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                    YOUR FRIEND'S IoT SETUP                          │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │ DHT22 Sensor (Temperature & Humidity)                        │  │
│  │ Microcontroller (Arduino/ESP8266/Raspberry Pi)               │  │
│  │ WiFi Module                                                  │  │
│  └──────────────────────────────────────────────────────────────┘  │
│                            ↓                                        │
│                  Sends JSON data every X seconds                    │
└──────────────────────────┬──────────────────────────────────────────┘
                           │ HTTP PUT/POST
                           ↓
         ┌─────────────────────────────────────┐
         │      FIREBASE REALTIME DATABASE     │
         │  https://dht-iot-007-default-     │
         │  rtdb.firebaseio.com/DHT.json     │
         │                                     │
         │  Current Data:                      │
         │  {                                  │
         │    "Temperature": 27.7,             │
         │    "Humidity": 59                   │
         │  }                                  │
         └─────────────────────────────────────┘
                           ↑
                  Fetches data every 10 sec
                           │
┌──────────────────────────────────────────────────────────────────────┐
│               YOUR DJANGO CROP RECOMMENDATION SERVER                 │
│  ┌────────────────────────────────────────────────────────────────┐ │
│  │ firebase_config.py                                             │ │
│  │ • Connects to Firebase URL                                    │ │
│  │ • Parses JSON response                                        │ │
│  │ • Handles multiple data formats                              │ │
│  │ • Returns data as Python dict                                │ │
│  └────────────────────────────────────────────────────────────────┘ │
│  ┌────────────────────────────────────────────────────────────────┐ │
│  │ firebase_views.py                                              │ │
│  │ • Takes sensor data                                           │ │
│  │ • Loads ML model & scaler                                    │ │
│  │ • Prepares 5 parameters: T, H, SM, Light, pH                │ │
│  │ • Makes prediction: Crop name & confidence                  │ │
│  │ • Returns JSON or HTML                                       │ │
│  └────────────────────────────────────────────────────────────────┘ │
│                                                                      │
│  Running on: http://localhost:8000                                 │
└────────────┬─────────────────────────────────────────────────────────┘
             │ Returns JSON/HTML
             ↓
┌──────────────────────────────────────────────────────────────────────┐
│                    YOUR WEBSITE (Browser)                            │
│  ┌────────────────────────────────────────────────────────────────┐ │
│  │ firebase_predict.html                                          │ │
│  │ • Fetches from Django API every 10 seconds                   │ │
│  │ • Updates sensor card with live values                       │ │
│  │ • Displays crop recommendation                               │ │
│  │ • Shows farming advice (planting, irrigation, precautions)  │ │
│  │ • Download report button                                     │ │
│  │ • Demo Mode for testing                                      │ │
│  └────────────────────────────────────────────────────────────────┘ │
│                                                                      │
│  Access at: http://localhost:8000/firebase-predict/                │
└──────────────────────────────────────────────────────────────────────┘
                           ↓
                     USER VIEWS LIVE
                    RECOMMENDATIONS
```

---

## Data Transformation Pipeline

### Step 1: Firebase Data (Raw)
```json
{
  "Temperature": 27.7,
  "Humidity": 59
}
```

### Step 2: Python Processing (firebase_config.py)
```python
{
    'sensor_id': 'DHT_Sensor',
    'temperature': 27.7,       # ← From Firebase
    'humidity': 59,            # ← From Firebase
    'soil_moisture': 50,       # ← Default (user hasn't added sensor yet)
    'light_intensity': 800,    # ← Default (user hasn't added sensor yet)
    'ph': 7.0                  # ← Default (user hasn't added sensor yet)
}
```

### Step 3: ML Model Input
```
Feature Vector = [27.7, 59, 50, 800, 7.0]
                   ↓    ↓   ↓   ↓   ↓
                   T    H  SM   L   pH
```

### Step 4: ML Model Processing
```
Input features → Scaler transforms → ML Classifier → Prediction
[27.7, 59, 50, 800, 7.0]
        ↓
scaled values (normalized)
        ↓
crop model.predict()
        ↓
Output: "Rice"
Confidence: 0.92 (92%)
```

### Step 5: Website Display
```
🌡️ Temperature: 27.7°C
💧 Humidity: 59%
🌱 Soil Moisture: 50%
☀️ Light Intensity: 800 lx
pH Level: 7.0

✅ Recommended Crop: RICE
📈 Confidence: 92%

🌾 Farming Methods: [list of advice]
💧 Irrigation: [list of advice]
❌ Avoid: [list of precautions]
```

---

## API Endpoints

### 1. Web Interface (Returns HTML)
```
GET /firebase-predict/
```
- Loads the prediction page
- Auto-refreshes every 10 seconds
- Has Demo Mode button

### 2. REST API (Returns JSON)
```
GET /api/live-prediction/
```

**Request:**
```bash
curl http://localhost:8000/api/live-prediction/
```

**Response (Success):**
```json
{
  "status": "success",
  "sensor_id": "DHT_Sensor",
  "sensor_data": {
    "temperature": 27.7,
    "humidity": 59,
    "soil_moisture": 50,
    "light_intensity": 800,
    "ph": 7.0
  },
  "prediction": {
    "crop": "Rice",
    "confidence": 0.92
  }
}
```

**Response (Error - No Firebase Data):**
```json
{
  "status": "no_data",
  "message": "No sensor data available from Firebase"
}
```

**Response (Error - Server Issue):**
```json
{
  "status": "error",
  "message": "Error fetching data from Firebase: [error details]"
}
```

---

## Configuration Files

### firebase_config.py
```python
# Firebase IoT data URL
FIREBASE_IOT_URL = "https://dht-iot-007-default-rtdb.firebaseio.com/DHT.json"

# Default values when sensors unavailable
DEFAULT_SENSOR_VALUES = {
    'temperature': 25,
    'humidity': 60,
    'soil_moisture': 50,
    'light_intensity': 800,
    'ph': 7.0
}

# Main function
def get_sensor_data_from_firebase():
    # Fetches from Firebase
    # Handles multiple data formats
    # Applies defaults for missing sensors
    # Returns list of sensor readings
```

### prediction/firebase_views.py
```python
# API endpoint
def get_live_prediction(request):
    # Fetches latest sensor data
    # Makes prediction
    # Returns JSON response

# Web interface
def predict_from_sensors(request):
    # Fetches latest sensor data
    # Makes prediction
    # Returns HTML with crop advice
```

### prediction/urls.py
```python
path('api/live-prediction/', get_live_prediction),    # API endpoint
path('firebase-predict/', predict_from_sensors),       # Web page
```

---

## Refresh Timeline Example

### 10:00:00 AM - Page Load
1. User opens `http://localhost:8000/firebase-predict/`
2. JavaScript calls `/api/live-prediction/`
3. Django fetches from Firebase
4. Returns current data
5. Website displays results

### 10:00:10 AM - Auto-Refresh #1
1. JavaScript timer triggers (10 second mark)
2. Calls `/api/live-prediction/` again
3. Firebase has new data: `{Temperature: 28.1, Humidity: 58}`
4. Website updates display
5. Updates timestamp

### 10:00:20 AM - Auto-Refresh #2
1. Calls API again
2. Firebase data unchanged
3. Website shows same values
4. Timestamp updates

### Continues Every 10 Seconds...
- Gets fresh data from Firebase
- Updates UI only if values change
- Keeps timestamp current

---

## Demo Mode Flow

### When Demo Mode is ON
```
User clicks "⚡ Demo Mode"
        ↓
demoModeOn = true
        ↓
Show random demo data (e.g., Rice)
        ↓
Every 10 seconds:
  - Pick random crop scenario
  - Update sensor values
  - Show different recommendation
  - Add "DEMO MODE ON" badge
        ↓
User clicks again to turn OFF
        ↓
demoModeOn = false
        ↓
Return to fetching real Firebase data
```

### Demo Data Samples
```javascript
"rice": {
  "sensor_data": {
    "temperature": 28, 
    "humidity": 75, 
    "soil_moisture": 70, 
    "light_intensity": 900, 
    "ph": 6.5
  },
  "crop": "Rice"
},
"wheat": {
  "sensor_data": {
    "temperature": 22, 
    "humidity": 50, 
    "soil_moisture": 40, 
    "light_intensity": 1000, 
    "ph": 7.2
  },
  "crop": "Wheat"
}
// ... and Maize, Potato, Cotton
```

---

## Sensor Data Variations Supported

### Format 1: Direct Keys (Current)
```json
{
  "Temperature": 27.7,
  "Humidity": 59,
  "Soil_Moisture": 65,
  "Light_Intensity": 950,
  "pH": 7.2
}
```

### Format 2: Lowercase Keys
```json
{
  "temperature": 27.7,
  "humidity": 59,
  "soil_moisture": 65,
  "light_intensity": 950,
  "ph": 7.2
}
```

### Format 3: Nested (Multiple Sensors)
```json
{
  "Sensor_1": {
    "Temperature": 27.7,
    "Humidity": 59
  },
  "Sensor_2": {
    "Temperature": 25.3,
    "Humidity": 62
  }
}
```

**The system handles ALL of these automatically!** 🤖

---

## Error Handling

### What Happens If Firebase is Unavailable?
```python
try:
    response = requests.get(FIREBASE_IOT_URL, timeout=5)
except:
    # Returns empty list, uses all defaults
    # Displays: "Unable to fetch sensor data from Firebase"
```

### What Happens If Data Format is Wrong?
```python
# Tries multiple key variations:
1. Checks for 'temperature' (lowercase)
2. Checks for 'Temperature' (capitalized)
3. Checks for nested sensor IDs
4. If nothing matches: Uses all default values
```

### What Happens If ML Model Not Found?
```python
if not model or not scaler:
    return JsonResponse({
        'status': 'error',
        'message': 'Prediction unavailable: ML model not loaded'
    })
```

---

## Performance Optimization

### Frontend (Browser)
- Fetches every 10 seconds (configurable)
- Only updates DOM elements if data changed
- Uses local cache for crop advice dictionary
- Demo mode doesn't make server requests

### Backend (Django)
- Caches ML model & scaler in memory
- Firebase request timeout: 5 seconds
- Returns JSON (lightweight, ~1KB)
- Handles multiple simultaneous requests

### Network
- Uses REST API (lightweight)
- No WebSocket overhead
- Firebase public endpoint (no auth overhead)
- ~1-2 second round trip time typical

---

## Monitoring & Debugging

### Check if Data is Flowing
```bash
# In terminal
curl -s https://dht-iot-007-default-rtdb.firebaseio.com/DHT.json | ConvertFrom-Json
```

### Check Server Logs
```bash
# Look for in Django console
"Error fetching data from Firebase: ..."
```

### Browser Console
```javascript
// Open: F12 → Console tab
// Look for error messages
// Should see:
// ✓ Successfully fetched /api/live-prediction/
// ✓ Updated sensor values
// ✓ Displayed prediction
```

### Test with Demo Mode
- If Demo Mode works but live data doesn't
- Problem is Firebase connection
- Check Firebase URL and friend's IoT

---

## Deployment Notes

### For Production
1. Change `localhost:8000` to your domain
2. Update Firebase URL if friend changes it
3. Add CORS headers if accessing from different domain
4. Consider HTTPS only
5. Add rate limiting to API endpoint
6. Monitor Firebase rate limits

### Firebase Rate Limits
- Free tier: ~25 simultaneous connections
- If >25 users accessing simultaneously, queue requests
- Consider caching predictions for 60 seconds

### Server Requirements
- Python 3.7+
- Django 3.0+
- scikit-learn (for ML model)
- requests library
- ~100MB RAM
- Internet connection to reach Firebase

---

## Success Indicators ✅

You'll know it's working when:
1. ✅ Page loads and shows sensor card
2. ✅ Values update every 10 seconds
3. ✅ Crop recommendation displays below
4. ✅ Farming advice appears
5. ✅ Timestamp updates on each refresh
6. ✅ Demo Mode shows different crops
7. ✅ Download Report button works
8. ✅ No errors in browser console

---

## Quick Fixes

| Issue | Quick Fix |
|-------|-----------|
| Page won't load | Check if Django server running |
| No data showing | Click "Refresh Now" button |
| Default values showing | Your friend hasn't added those sensors yet |
| Confidence is 0% | ML model not loaded, train it first |
| Recommendation changes every refresh | This is normal with live data! |
| Demo Mode not working | Check browser console for JS errors |

---

**Your system is ready to auto-fetch real-time IoT data!** 🌾✨

No more manual form entry. Your predictions are now powered by your friend's live sensors.
