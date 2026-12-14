# Python: analytics microservice
from fastapi import FastAPI
from pydantic import BaseModel
app = FastAPI(title="CODEVERSE Analytics")
class Scores(BaseModel):
    values: list[float]
@app.get("/health")
def health():
    return {"service":"python-analytics","status":"ok"}
@app.post("/average")
def average(data: Scores):
    if not data.values:
        return {"error":"At least one score is required"}
    return {"average":sum(data.values)/len(data.values),"count":len(data.values)}
