from pydantic import BaseModel, Field
from typing import Optional


class ChatRequest(BaseModel):
    message: str = Field(..., min_length=1, description="User's message")
    context: Optional[str] = Field(
        None,
        description="Optional context: current month spending/income summary from backend",
    )


class ChatResponse(BaseModel):
    reply: str
    confidence: float
