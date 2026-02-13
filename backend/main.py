import os
import jwt
from fastapi import FastAPI, HTTPException, Header
from pydantic import BaseModel

SUPABASE_JWT_SECRET = os.getenv("SUPABASE_JWT_SECRET", "")

app = FastAPI(title="FineFix AU API")

def require_user(authorization: str | None):
  if not authorization or not authorization.startswith("Bearer "):
    raise HTTPException(status_code=401, detail="Missing token")
  token = authorization.replace("Bearer ", "").strip()
  try:
    payload = jwt.decode(token, SUPABASE_JWT_SECRET, algorithms=["HS256"], options={"verify_aud": False})
    return payload.get("sub")
  except Exception:
    raise HTTPException(status_code=401, detail="Invalid token")

class AppealRequest(BaseModel):
  fine_type: str
  reason: str
  extra_details: str | None = None
  state: str | None = "NSW"

@app.get("/health")
def health():
  return {"ok": True}

@app.post("/ai/generate-appeal")
def generate_appeal(body: AppealRequest, authorization: str | None = Header(default=None)):
  _user_id = require_user(authorization)

  letter = f"""To whom it may concern,

I am writing to request a review of the {body.fine_type} infringement.

State: {body.state or "N/A"}

Reason for review:
{body.reason}

Additional details:
{body.extra_details or "N/A"}

I respectfully request that you consider my circumstances and advise the outcome.

Sincerely,
[Your full name]
[Your address]
"""
  return {"letter": letter}