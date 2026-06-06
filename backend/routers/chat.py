from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import List
import httpx, os
from database import get_db
from models.chat import ChatMessage
from schemas.chat import ChatMessageResponse, ChatSendRequest
from utils.auth import get_current_user
from models.user import Usuario

router = APIRouter(prefix="/chat", tags=["Chat"])

OLLAMA_URL = os.getenv("OLLAMA_URL", "http://localhost:11434")
OLLAMA_MODEL = os.getenv("OLLAMA_MODEL", "llama3")

@router.get("/messages", response_model=List[ChatMessageResponse])
def get_messages(db: Session = Depends(get_db), current_user: Usuario = Depends(get_current_user)):
    return db.query(ChatMessage).filter(ChatMessage.usuario_id == current_user.id).order_by(ChatMessage.created_at.asc()).all()

@router.post("/send", response_model=ChatMessageResponse)
async def send_message(request: ChatSendRequest, db: Session = Depends(get_db), current_user: Usuario = Depends(get_current_user)):
    user_msg = ChatMessage(role="user", content=request.message, usuario_id=current_user.id)
    db.add(user_msg)
    db.commit()
    history = db.query(ChatMessage).filter(ChatMessage.usuario_id == current_user.id).order_by(ChatMessage.created_at.asc()).all()
    prompt = "\n".join([f"{m.role}: {m.content}" for m in history])
    try:
        async with httpx.AsyncClient(timeout=60) as client:
            response = await client.post(f"{OLLAMA_URL}/api/generate",
                                         json={"model": OLLAMA_MODEL, "prompt": prompt, "stream": False})
        ai_text = response.json().get("response", "Sin respuesta")
    except Exception:
        raise HTTPException(status_code=503, detail="Ollama no disponible")
    ai_msg = ChatMessage(role="assistant", content=ai_text, usuario_id=current_user.id)
    db.add(ai_msg)
    db.commit()
    db.refresh(ai_msg)
    return ai_msg