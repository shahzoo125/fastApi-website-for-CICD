"""Tests for main FastAPI application."""
import pytest
from fastapi.testclient import TestClient
from app.main import app


client = TestClient(app)


def test_root():
    """Test root endpoint."""
    response = client.get("/")
    assert response.status_code == 200
    assert "message" in response.json()
    assert response.json()["status"] == "running"


def test_health():
    """Test health check endpoint."""
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json()["status"] == "healthy"


def test_get_items():
    """Test get items endpoint."""
    response = client.get("/api/v1/items")
    assert response.status_code == 200
    assert "items" in response.json()
    assert response.json()["total"] == 3


def test_get_item():
    """Test get specific item endpoint."""
    response = client.get("/api/v1/items/1")
    assert response.status_code == 200
    assert response.json()["id"] == 1
    assert response.json()["name"] == "Item 1"


def test_create_item():
    """Test create item endpoint."""
    response = client.post("/api/v1/items?name=Test&price=9.99")
    assert response.status_code == 200
    assert response.json()["message"] == "Item created successfully"
    assert response.json()["item"]["name"] == "Test"
