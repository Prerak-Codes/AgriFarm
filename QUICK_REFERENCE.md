# 🎯 QUICK REFERENCE CARD - Your IoT System

## 🚀 Start Here (30 seconds)

### 1. Run Server
```bash
python manage.py runserver
```

### 2. Open Browser
```
http://localhost:8000/firebase-predict/
```

### 3. See Live Data! ✨
Data automatically fetches from Firebase every 10 seconds

---

## 📊 What You'll See

```
🌡️ Temperature: 27.7°C (from friend's IoT)
💧 Humidity: 59% (from friend's IoT)
🌱 Soil Moisture: 50% (smart default)
☀️ Light: 800 lx (smart default)
pH: 7.0 (smart default)

✅ RECOMMENDED: RICE (92% confidence)

🌾 Farming advice + Irrigation tips + What to avoid
```

---

## 🎮 Demo Mode

Click **"⚡ Demo Mode"** button to:
- See different crops rotating
- Test UI without live data
- Click again to return to live

---

## 📱 API Access

```bash
curl http://localhost:8000/api/live-prediction/
```

Returns: JSON with sensor data + crop prediction

---

## 📚 Documentation

| File | Purpose |
|------|---------|
| QUICK_START_IOT.md | Start here! |
| README_IOT_SYSTEM.md | Full overview |
| IOT_AUTO_FETCH_SETUP.md | Detailed setup |
| VISUAL_GUIDE.md | UI walkthrough |
| DATA_FLOW_REFERENCE.md | Technical details |
| ACCOMPLISHMENTS.md | What was done |
| SETUP_CHECKLIST.md | Complete checklist |

---

## 🔗 Firebase URL

```
https://dht-iot-007-default-rtdb.firebaseio.com/DHT.json
```

**Current Data:**
```json
{"Temperature": 27.7, "Humidity": 59}
```

---

## ⚡ Key Features

✅ Auto-fetch from Firebase (every 10 sec)
✅ Real-time sensor display
✅ ML-powered predictions
✅ Farming advice generated
✅ Demo mode for testing
✅ REST API for apps
✅ Smart defaults for missing sensors
✅ Error handling & fallbacks

---

## 🛠️ When Friend Adds Sensors

Just send to Firebase, system auto-detects:
- Soil Moisture: `"Soil_Moisture": 65`
- pH: `"pH": 7.2`
- Light: `"Light_Intensity": 950`

**No code changes needed!**

---

## 🆘 Quick Fixes

| Problem | Fix |
|---------|-----|
| Page won't load | Run: `python manage.py runserver` |
| No data | Click "Refresh Now" button |
| No recommendation | Click Demo Mode to test |
| Data not updating | Refresh page or restart server |

---

## 📈 System Status

✅ **FULLY OPERATIONAL**

Firebase: ✅ Connected
Fetching: ✅ Active
Predictions: ✅ Running
UI: ✅ Live
API: ✅ Responding

---

## 🎉 You're Ready!

Your IoT real-time crop recommendation system is:
- ✅ Automatically fetching data
- ✅ Generating instant recommendations
- ✅ Updating in real-time
- ✅ Zero manual entry needed

**No more form filling. Just pure automation!** 🚀

---

**Status: READY FOR USE**
**Last Updated: January 9, 2026**
