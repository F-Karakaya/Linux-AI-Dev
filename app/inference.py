import os
import sys
import logging
import json
import random
import time
from fastapi import FastAPI, HTTPException, BackgroundTasks
from pydantic import BaseModel
import uvicorn

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

app = FastAPI(title="AI Inference Service", version="1.0.0")

# Mock Model Loader
class ModelWrapper:
    def __init__(self, model_path="checkpoints/final_model.pth"):
        self.model_path = model_path
        self.loaded = False
        self.load_model()

    def load_model(self):
        logger.info(f"Loading model from {self.model_path}...")
        # Simulate loading delay
        time.sleep(2) 
        if os.path.exists(self.model_path):
             logger.info("Model file found. Loading weights...")
        else:
             logger.warning("Model file not found. Initializing with random weights.")
        self.loaded = True
        logger.info("Model loaded successfully.")

    def predict(self, data):
        if not self.loaded:
            raise RuntimeError("Model not loaded")
        
        # Simulate inference computation
        time.sleep(0.1)
        
        # Mock prediction logic
        input_length = len(data.get("text", ""))
        confidence = 0.5 + (min(input_length, 100) / 200.0) + random.uniform(-0.05, 0.05)
        # return random class
        classes = ["positive", "negative", "neutral"]
        prediction = classes[hash(data.get("text", "")) % 3]
        
        return {"class": prediction, "confidence": min(0.99, max(0.01, confidence))}

model = None

@app.on_event("startup")
async def startup_event():
    global model
    logger.info("System startup initiated...")
    model = ModelWrapper()

@app.on_event("shutdown")
async def shutdown_event():
    logger.info("System shutdown initiated...")

class InferenceRequest(BaseModel):
    text: str
    request_id: str = "req_0"

@app.get("/health")
def health_check():
    return {"status": "healthy", "service": "inference_api"}

@app.post("/predict")
def predict(request: InferenceRequest, background_tasks: BackgroundTasks):
    if not model:
        raise HTTPException(status_code=503, detail="Model not initialized")
    
    logger.info(f"Received inference request: {request.request_id}")
    
    try:
        result = model.predict(request.dict())
        return {
            "request_id": request.request_id,
            "result": result
        }
    except Exception as e:
        logger.error(f"Inference failed: {str(e)}")
        raise HTTPException(status_code=500, detail="Internal Server Error")

if __name__ == "__main__":
    # In production, this would be run via gunicorn/uvicorn cli
    # e.g., uvicorn inference:app --host 0.0.0.0 --port 8000
    uvicorn.run(app, host="0.0.0.0", port=8000)
