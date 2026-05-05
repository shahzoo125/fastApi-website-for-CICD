"""Main FastAPI application."""
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
import logging

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = FastAPI(
    title="FastAPI Application",
    description="A production-ready FastAPI application",
    version="1.0.0"
)

# Add CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/")
async def root():
    """Root endpoint."""
    return {
        "message": "Welcome to FastAPI Application",
        "version": "1.0.0",
        "status": "running"
    }


@app.get("/health")
async def health_check():
    """Health check endpoint for monitoring."""
    return JSONResponse(
        status_code=200,
        content={"status": "healthy", "message": "Application is running"}
    )


@app.get("/api/v1/items")
async def get_items():
    """Get items endpoint."""
    return {
        "items": [
            {"id": 1, "name": "Item 1", "price": 9.99},
            {"id": 2, "name": "Item 2", "price": 19.99},
            {"id": 3, "name": "Item 3", "price": 29.99},
        ],
        "total": 3
    }


@app.get("/api/v1/items/{item_id}")
async def get_item(item_id: int):
    """Get specific item by ID."""
    return {
        "id": item_id,
        "name": f"Item {item_id}",
        "price": 9.99 * item_id,
        "description": "Sample item description"
    }


@app.post("/api/v1/items")
async def create_item(name: str, price: float):
    """Create a new item."""
    return {
        "message": "Item created successfully",
        "item": {
            "id": 4,
            "name": name,
            "price": price
        }
    }


@app.on_event("startup")
async def startup_event():
    """Run on application startup."""
    logger.info("Application startup")


@app.on_event("shutdown")
async def shutdown_event():
    """Run on application shutdown."""
    logger.info("Application shutdown")


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
