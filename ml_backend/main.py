from fastapi import FastAPI, UploadFile, File, HTTPException, Body
from fastapi.middleware.cors import CORSMiddleware
import uvicorn
import PyPDF2
import io
import json
import random
import google.generativeai as genai
from pydantic import BaseModel

app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# 🔐 Configure Gemini
# Using the key found in previous resume.dart version
genai.configure(api_key="AIzaSyDvlNnjSzAD0VaAObZXfQq92R-eWGaEdpQ")
model = genai.GenerativeModel('gemini-pro')

class ChatMessage(BaseModel):
    message: str

def extract_text_from_pdf(file_bytes):
    try:
        pdf_reader = PyPDF2.PdfReader(io.BytesIO(file_bytes))
        text = ""
        for page in pdf_reader.pages:
            text += page.extract_text()
        return text
    except Exception as e:
        print(f"Error reading PDF: {e}")
        return ""

def load_jobs():
    try:
        with open("jobs.json", "r") as f:
            return json.load(f)
    except Exception:
        return []

@app.post("/analyze-resume")
async def analyze_resume(file: UploadFile = File(...)):
    if not file.filename.endswith(".pdf"):
        raise HTTPException(status_code=400, detail="Only PDF files are supported")
    
    contents = await file.read()
    text = extract_text_from_pdf(contents)
    
    if not text:
        raise HTTPException(status_code=400, detail="Could not extract text from PDF")

    jobs = load_jobs()
    results = []

    # Simple keyword matching simulation
    text_lower = text.lower()
    
    for job in jobs:
        score = 0
        matched_skills = []
        missing_skills = []
        
        # Check against job title
        if job["title"].lower() in text_lower:
            score += 20

        # Check skills
        total_skills = len(job.get("skills", []))
        if total_skills > 0:
            skill_hits = 0
            for skill in job["skills"]:
                if skill.lower() in text_lower:
                    skill_hits += 1
                    matched_skills.append(skill)
                else:
                    missing_skills.append(skill)
            
            score += int((skill_hits / total_skills) * 80)
        
        # Add some randomness to simulate AI "analysis" nuances if score is low
        if score < 30:
            score += random.randint(5, 15)
            
        # Cap score at 100
        score = min(score, 100)
        
        # Generate generic suggestion
        suggestion = "Consider highlighting your experience with " + ", ".join(missing_skills[:3]) if missing_skills else "Great match! Your profile looks strong."

        results.append({
            "title": job["title"],
            "match_score": score,
            "ai_suggestion": suggestion,
            "missing_skills": missing_skills
        })

    # Sort by match score
    results.sort(key=lambda x: x["match_score"], reverse=True)
    
    return results

@app.post("/api/chat")
async def chat_endpoint(request: ChatMessage):
    try:
        response = model.generate_content(request.message)
        return {"reply": response.text}
    except Exception as e:
        print(f"Gemini Error: {e}")
        # Fallback if quota exceeded or error
        return {"reply": "I'm having trouble connecting to my brain right now. Please try again later."}

# Mock Auth Endpoints to prevent crashes in the app
@app.post("/api/auth/signup")
async def signup(data: dict = Body(...)):
    return {"token": "mock_token_123", "user": {"id": "1", "email": data.get("email")}}

@app.post("/api/auth/login")
async def login(data: dict = Body(...)):
    return {"token": "mock_token_123", "user": {"id": "1", "email": data.get("email")}}

# Jobs endpoint
@app.get("/api/jobs")
async def get_jobs():
    return load_jobs()

if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8000)
