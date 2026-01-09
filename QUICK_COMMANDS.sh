#!/bin/bash
# Quick Commands - Live Auto-Prediction Crop Recommendation System

# ==================== SETUP ====================

# 1. Install dependencies
pip install -r firebase_requirements.txt

# 2. Run Django migrations
python manage.py migrate

# 3. Start Django server
python manage.py runserver

# ==================== TESTING ====================

# Test sensor data endpoint (with test data)
curl -X POST http://localhost:8000/predict/api/receive-sensor-data/ \
  -H "Content-Type: application/json" \
  -d '{
    "sensor_id": "sensor_1",
    "temperature": 25.5,
    "humidity": 60,
    "soil_moisture": 45,
    "light_intensity": 800,
    "ph": 7.2
  }'

# Get live prediction as JSON
curl http://localhost:8000/predict/api/live-prediction/

# Get specific sensor readings
curl http://localhost:8000/predict/api/sensor/sensor_1/readings/

# ==================== WEB INTERFACES ====================

# Open automatic prediction interface (auto-refresh every 10 seconds)
# http://localhost:8000/predict/firebase-predict/

# Open manual prediction interface (for testing)
# http://localhost:8000/predict/

# ==================== TRAINING ====================

# Train model with Firebase data
cd ml_model
python train_model_firebase.py

# ==================== DEPLOYMENT ====================

# For production with Gunicorn:
pip install gunicorn
gunicorn crop_project.wsgi --bind 0.0.0.0:8000

# For production with uWSGI:
pip install uwsgi
uwsgi --http :8000 --wsgi-file crop_project/wsgi.py

# ==================== MONITORING ====================

# View Django logs
python manage.py runserver 2>&1 | tee django.log

# Check if sensors are sending data (run this in Django shell)
python manage.py shell
# Then in shell:
# from firebase_config import get_sensor_data_from_firebase
# print(get_sensor_data_from_firebase())

# ==================== DATABASE ====================

# Backup Firebase data (using Firebase CLI)
# firebase database:get /sensor_data > backup.json

# Export sensor data
python manage.py shell
# from prediction.models import SensorData
# import csv
# with open('sensor_data_export.csv', 'w') as f:
#     writer = csv.writer(f)
#     for sensor in SensorData.objects.all():
#         writer.writerow([...])

# ==================== TROUBLESHOOTING ====================

# Check Firebase connection
python manage.py shell
# from firebase_config import get_db
# print(get_db())

# List all sensor data from Firebase
python manage.py shell
# from firebase_config import get_sensor_data_from_firebase
# data = get_sensor_data_from_firebase()
# for sensor_id, readings in data.items():
#     print(f"{sensor_id}: {readings}")

# Check model files exist
ls -la ml_model/crop_model.pkl ml_model/scaler.pkl

# ==================== API USAGE EXAMPLES ====================

# Python example - Send sensor data
# import requests
# import json
# 
# payload = {
#     "sensor_id": "sensor_1",
#     "temperature": 25.5,
#     "humidity": 60,
#     "soil_moisture": 45,
#     "light_intensity": 800,
#     "ph": 7.2
# }
# 
# response = requests.post(
#     "http://localhost:8000/predict/api/receive-sensor-data/",
#     json=payload
# )
# print(response.json())

# JavaScript example - Get live predictions
# fetch('http://localhost:8000/predict/api/live-prediction/')
#     .then(response => response.json())
#     .then(data => {
#         console.log('Predicted crop:', data.prediction.crop);
#         console.log('Confidence:', data.prediction.confidence);
#     })

# ==================== DOCUMENTATION ====================

# Read these files in order:
# 1. README_AUTOPREDICT.md - Overview
# 2. LIVE_SYSTEM_GUIDE.md - Architecture & API
# 3. IOT_FIREBASE_SETUP_GUIDE.md - Setup instructions
# 4. ARCHITECTURE_FLOWCHART.md - Visual diagrams
# 5. IMPLEMENTATION_CHECKLIST.md - Feature list

# ==================== QUICK REFERENCE ====================

# System Status:
# ✓ Zero manual input
# ✓ Auto-fetch from Firebase
# ✓ Auto-predict crop
# ✓ Auto-refresh UI (10 seconds)
# ✓ Real-time recommendations
# ✓ Mobile responsive
# ✓ REST API enabled

# To access the system:
# Web Interface: http://localhost:8000/predict/firebase-predict/
# REST API: http://localhost:8000/predict/api/live-prediction/

# IoT Endpoint:
# POST http://your-domain.com/predict/api/receive-sensor-data/
# Send sensor data every 60 seconds

# ==================== COMMON ISSUES & FIXES ====================

# Issue: Firebase connection fails
# Fix: 
#   - Ensure serviceAccountKey.json in project root
#   - Check firebase_config.py credentials
#   - Verify Firebase project exists

# Issue: No sensor data appears
# Fix:
#   - Check IoT device is sending POST requests
#   - Test with curl (see above)
#   - Check Django logs

# Issue: Predictions not showing
# Fix:
#   - Train model: python ml_model/train_model_firebase.py
#   - Check crop_model.pkl exists
#   - Check scaler.pkl exists

# Issue: Web page doesn't auto-refresh
# Fix:
#   - Check browser JavaScript is enabled
#   - Check Django logs for errors
#   - Refresh manually with F5

# ==================== SYSTEM FLOW ====================

# Data Flow:
# IoT Sensors
#    ↓ (Every 60s)
# POST /api/receive-sensor-data/
#    ↓
# Firebase (Save)
#    ↓
# Django (Predict)
#    ↓
# Web Interface (Display)
#    ↓ (Auto-refresh every 10s)
# User sees latest predictions

# ==================== NEXT STEPS ====================

# 1. Setup Firebase account (if not done)
# 2. Deploy IoT code to sensors
# 3. Start Django: python manage.py runserver
# 4. Open: http://localhost:8000/predict/firebase-predict/
# 5. Watch automatic predictions flow in!

echo "✓ System Ready!"
echo "✓ Start Django: python manage.py runserver"
echo "✓ Open: http://localhost:8000/predict/firebase-predict/"
echo "✓ System will auto-fetch from Firebase & auto-predict every 10 seconds"
