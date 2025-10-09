from dataclasses import dataclass
from typing import Optional, Dict, Any
from datetime import datetime

@dataclass
class PaymentRequest:
    order_id: str
    amount: int
    currency: str
    method: str
    card_number: Optional[str] = None
    card_name: Optional[str] = None
    card_expiry_month: Optional[int] = None
    card_expiry_year: Optional[int] = None
    card_cvv: Optional[str] = None
    upi_id: Optional[str] = None
    bank_code: Optional[str] = None
    wallet: Optional[str] = None
    customer_name: Optional[str] = None
    customer_email: Optional[str] = None
    customer_phone: Optional[str] = None

@dataclass
class PaymentResponse:
    success: bool
    payment_id: Optional[str] = None
    order_id: Optional[str] = None
    status: Optional[str] = None
    message: str = ""
    data: Optional[Dict[str, Any]] = None

@dataclass
class PaymentStatus:
    payment_id: str
    order_id: str
    status: str
    amount: int
    currency: str
    method: str
    created_at: datetime
    captured_at: Optional[datetime] = None
    failed_reason: Optional[str] = None

# In-memory storage for demo purposes
# In production, use a real database
payment_statuses = {}
