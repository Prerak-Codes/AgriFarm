# 🌾 IoT Real-Time Data Auto-Fetch Setup

## Overview
Your system is now configured to **automatically fetch real-time IoT data from Firebase** and generate crop recommendations without any manual data entry.

---

## How It Works

```
┌─────────────────────┐
│  Friend's IoT Box   │
│  (DHT Sensors)      │
└──────────┬──────────┘
           │ Sends data
           ↓
┌─────────────────────────────────────────────────────────┐
│  Firebase Real-time Database                            │
│  URL: https://dht-iot-007-default-rtdb.firebaseio.com/  │
│  Endpoint: /DHT.json                                    │
└──────────┬──────────────────────────────────────────────┘
           │ Fetches every 10 sec
           ↓
┌──────────────────────────────────────────────────────────┐
│  Your Django Server (crop_reccomendation)                │
│  ├─ firebase_config.py (fetches Firebase data)          │
│  └─ firebase_views.py (generates predictions)           │
└──────────┬───────────────────────────────────────────────┘
           │ Sends predictions
           ↓
┌──────────────────────────────────────────────────────────┐
│  Your Website - firebase_predict.html                   │
│  ├─ Displays live sensor values                         │
│  ├─ Shows crop recommendation                           │
│  └─ Displays farming advice                             │
└──────────────────────────────────────────────────────────┘
```

---

## Current Firebase Data Structure

Your friend's IoT is currently sending:
```json
{
  "Humidity": 59,
  "Temperature": 27.7
}
```

**Status**: ✅ Temperature & Humidity detected

---

## Features Activated

### 1. **Auto-Fetch from Firebase** ✅
- Automatically retrieves data from your friend's IoT every 10 seconds
- No manual form entry needed
- Handles both lowercase and capitalized keys

### 2. **Smart Default Values** ✅
When sensors are missing, the system uses intelligent defaults:
- Temperature: 25°C
- Humidity: 60%
- Soil Moisture: 50%
- Light Intensity: 800 lx
- pH Level: 7.0

### 3. **Real-Time Updates** ✅
- Page updates every 10 seconds
- Shows "Last Updated" timestamp
- Live indicator pulses when active

### 4. **Demo Mode** ⚡ NEW
- Click "⚡ Demo Mode" button to see the system in action
- Rotates through different crop scenarios every 10 seconds
- Perfect for testing without IoT data
- Shows what the UI looks like with all sensors working

---

## Setup Instructions

### Step 1: Verify Firebase URL is Correct
Your system uses: `https://dht-iot-007-default-rtdb.firebaseio.com/DHT.json`

To test it manually:
```bash
# In PowerShell
Invoke-WebRequest "https://dht-iot-007-default-rtdb.firebaseio.com/DHT.json"

# Or in terminal
curl "https://dht-iot-007-default-rtdb.firebaseio.com/DHT.json"
```

### Step 2: Start Your Django Server
```bash
python manage.py runserver
```

### Step 3: Visit the Prediction Page
```
http://localhost:8000/predict-firebase/
```

### Step 4: Watch the Magic ✨
- Data appears automatically from Firebase
- Updates every 10 seconds
- Crop recommendation displays below

### Step 5: Test Demo Mode
- Click "⚡ Demo Mode" button
- See different crop recommendations
- Returns to live data when you turn it off

---

## What Sensor Data is Used?

The system processes **5 parameters** in this order:
1. **Temperature** (°C) - From DHT sensor
2. **Humidity** (%) - From DHT sensor
3. **Soil Moisture** (%) - Will be added to Firebase later
4. **Light Intensity** (lx) - Will be added to Firebase later
5. **pH Level** - Will be added to Firebase later

---

## When Your Friend Adds More Sensors

### Add Soil Moisture Sensor
Once your friend adds soil moisture data to Firebase:
```json
{
  "Temperature": 27.7,
  "Humidity": 59,
  "Soil_Moisture": 65    ← Add this
}
```

The system will automatically use it instead of the default value!

### Add pH Sensor
```json
{
  "Temperature": 27.7,
  "Humidity": 59,
  "Soil_Moisture": 65,
  "pH": 7.2              ← Add this
}
```

### Add Light Intensity Sensor
```json
{
  "Temperature": 27.7,
  "Humidity": 59,
  "Soil_Moisture": 65,
  "pH": 7.2,
  "Light_Intensity": 950 ← Add this
}
```

The Python code handles all these variations automatically!

---

## API Endpoints

### 1. **Prediction Page (Web Interface)**
```
GET /predict-firebase/
```
Returns: HTML page with live updates

### 2. **API Endpoint (For Mobile/Custom Apps)**
```
GET /api/live-prediction/
```

Returns JSON:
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

---

## Troubleshooting

### Issue: "Waiting for IoT sensor data..."
**Solution:**
1. Check if Firebase URL is accessible: `https://dht-iot-007-default-rtdb.firebaseio.com/DHT.json`
2. Ask your friend if IoT is sending data
3. Try clicking "Refresh Now" button
4. Check server console for error messages

### Issue: No crop recommendation showing
**Solution:**
1. Make sure ML model is trained and saved
2. Check if `crop_model.pkl` and `scaler.pkl` exist in `ml_model/`
3. Click "⚡ Demo Mode" to test the UI

### Issue: Only temperature/humidity showing, soil/pH show default values
**This is normal!** Your friend hasn't added those sensors yet. The system displays defaults until they add them.

---

## File Changes Made

### 📝 `firebase_config.py`
- Added `DEFAULT_SENSOR_VALUES` dictionary
- Added `get_safe_float()` function for robust data handling
- Updated `get_sensor_data_from_firebase()` to use smart defaults
- Added timeout to prevent hanging requests

### 📝 `prediction/firebase_views.py`
- Already configured correctly ✅
- `get_live_prediction()` - API endpoint
- `predict_from_sensors()` - Web interface

### 📝 `templates/firebase_predict.html`
- Added "⚡ Demo Mode" button
- Changed refresh rate from 30s to 10s
- Added "Last Updated" timestamp
- Added demo data for testing
- Improved error handling with AJAX error display
- Added Firebase URL display

---

## Customization

### Change Refresh Rate
In `firebase_predict.html`, find this line:
```javascript
setInterval(() => {
    if (!demoModeOn) {
        updateSensorData();
    }
}, 10000);  // Change 10000 to desired milliseconds
```

- 10000 = 10 seconds
- 5000 = 5 seconds
- 30000 = 30 seconds

### Change Default Values
In `firebase_config.py`:
```python
DEFAULT_SENSOR_VALUES = {
    'temperature': 25,      # Change this
    'humidity': 60,         # Change this
    'soil_moisture': 50,    # Change this
    'light_intensity': 800, # Change this
    'ph': 7.0               # Change this
}
```

### Add Custom Sensor IDs
If your friend has multiple IoT devices with different names:
```python
# Just send sensor_id in Firebase data:
{
  "sensor_id": "Field_A_North",
  "Temperature": 27.7,
  "Humidity": 59
}
```

---

## Data Flow Example

**Time: 10:15:00 AM**

1. **IoT Device sends**: `{"Humidity": 59, "Temperature": 27.7}`
2. **Firebase stores**: The data
3. **Django fetches**: Using `firebase_config.py`
4. **System fills missing**: Adds default soil_moisture=50, light=800, ph=7
5. **ML Model predicts**: Based on all 5 parameters
6. **Website displays**: 
   - Temperature: 27.7°C
   - Humidity: 59%
   - Soil Moisture: 50% (default)
   - Light: 800 lx (default)
   - pH: 7.0 (default)
   - **Recommendation: Rice** (with 92% confidence)

---

## Next Steps

### To Add Soil Moisture to Firebase:
Ask your friend to add a soil moisture sensor and update Firebase:
```bash
# At Firebase URL /DHT.json
PUT https://dht-iot-007-default-rtdb.firebaseio.com/DHT.json
{
  "Temperature": 27.7,
  "Humidity": 59,
  "Soil_Moisture": 65
}
```

### To Add More IoT Locations:
If multiple IoT boxes are used:
```json
{
  "Field_1": {
    "Temperature": 27.7,
    "Humidity": 59,
    "Soil_Moisture": 65
  },
  "Field_2": {
    "Temperature": 25.3,
    "Humidity": 62,
    "Soil_Moisture": 58
  }
}
```

The system will automatically use the first sensor's data!

---

## Support

If anything doesn't work:
1. Check browser console for errors (F12 → Console)
2. Check Django server logs for error messages
3. Verify Firebase URL is working
4. Try the "⚡ Demo Mode" button to verify UI works

Happy farming! 🌾
