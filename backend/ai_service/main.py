from fastapi import FastAPI, HTTPException, Header, Depends
from pydantic import BaseModel, conlist
from typing import List, Optional
import os

app = FastAPI(title="Memora AI Health Service")

# Simple Security: API Key for internal backend-to-ai communication
# In production, use environment variables and complex secrets
AI_API_KEY = os.getenv("AI_SERVICE_API_KEY", "memora_internal_ai_secret_dev")

def verify_api_key(x_api_key: str = Header(...)):
    if x_api_key != AI_API_KEY:
        raise HTTPException(status_code=403, detail="Forbidden: Invalid Internal API Key")

class ActivityLog(BaseModel):
    action: str
    timestamp: str

class TaskHistory(BaseModel):
    title: str
    status: str  # 'completed', 'missed', 'pending'

class RiskLevelRequest(BaseModel):
    userId: str
    # Payload limit: Prevent Resource-Exhaustion/OOM attacks
    taskHistory: conlist(TaskHistory, max_length=50) 
    inactivityMinutes: int


@app.get("/")
def read_root():
    return {"message": "Memora AI Risk Assessment Service is online"}

@app.post("/predict-risk")
async def predict_risk(data: RiskLevelRequest):
    """
    Analyzes task history and inactivity to calculate a health risk score.
    In a real-world app, this would use a pre-trained scikit-learn or TensorFlow model.
    """
    missed_tasks = len([t for t in data.taskHistory if t.status == 'missed'])
    inactivity = data.inactivityMinutes
    
    # Simple Heuristic-based Scoring (Mocking AI Prediction)
    # Risk Score scale 0 - 100
    risk_score = 0
    risk_score += (missed_tasks * 20)
    risk_score += (inactivity * 2)
    
    # Cap at 100
    risk_score = min(risk_score, 100)
    
    level = "low"
    if risk_score > 70:
        level = "high"
    elif risk_score > 30:
        level = "medium"
        
    recommendations = []
    if level == "high":
        recommendations.append("Immediate wellness check suggested.")
    if missed_tasks > 2:
        recommendations.append("Review medication compliance.")

    return {
        "userId": data.userId,
        "riskScore": risk_score,
        "level": level,
        "recommendations": recommendations,
        "anomalyDetected": missed_tasks > 3 or inactivity > 120
    }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
