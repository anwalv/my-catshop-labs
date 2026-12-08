import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import pytest
import requests
import app as catshop_app


@pytest.fixture()
def client(tmp_path, monkeypatch):
    """Ізольований тестовий клієнт Flask із тимчасовим файлом замість /data/visits.txt."""
    temp_counter = tmp_path / "visits.txt"
    monkeypatch.setattr(catshop_app, "COUNTER_FILE", temp_counter)
    monkeypatch.setattr(catshop_app, "DATABASE_URL", None)
    catshop_app.app.config["TESTING"] = True

    with catshop_app.app.test_client() as test_client:
        yield test_client


def test_health_returns_ok(client):
    """Перевіряє, що /health відповідає 200 OK і текстом 'ok'."""
    response = client.get("/health")
    assert response.status_code == 200
    assert response.data.decode("utf-8").strip() == "ok"


def test_ready_reports_file_store(client, tmp_path):
    """Перевіряє, що /ready підтверджує готовність і вказує правильний шлях до сховища."""
    response = client.get("/ready")
    assert response.status_code == 200
    assert response.get_json() == {
        "ready": True,
        "store": f"file:{tmp_path / 'visits.txt'}",
    }


def test_visits_increments_sequentially(client):
    """Перевіряє, що кожен запит до /visits збільшує лічильник на 1."""
    first = client.get("/visits")
    assert first.status_code == 200
    assert first.get_json() == {"visits": 1, "store": "file"}

    second = client.get("/visits")
    assert second.status_code == 200
    assert second.get_json() == {"visits": 2, "store": "file"}


def test_visits_persists_state_to_file(client, tmp_path):
    """Перевіряє, що лічильник реально записується у файл на диску, а не висить у пам'яті."""
    client.get("/visits")
    client.get("/visits")
    client.get("/visits")

    counter_file = tmp_path / "visits.txt"
    assert counter_file.exists()
    assert counter_file.read_text(encoding="utf-8").strip() == "3"


def test_ready_returns_503_when_database_unreachable(client, monkeypatch):
    """Перевіряє, що при налаштованій, але недоступній БД, /ready чесно віддає 503."""
    monkeypatch.setattr(
        catshop_app,
        "DATABASE_URL",
        "postgresql://user:pass@127.0.0.1:1/nonexistent",
    )
    response = client.get("/ready")
    assert response.status_code == 503
    payload = response.get_json()
    assert payload["ready"] is False
    assert "error" in payload


def test_unknown_route_returns_404(client):
    """Перевіряє, що неіснуючий шлях повертає 404, а не 500."""
    assert client.get("/nope").status_code == 404


class FakePartnerResponse:
    """Підробна відповідь партнера: справжній API з тестів викликати не можна."""

    def raise_for_status(self):
        pass

    def json(self):
        return {"sku": "MK-II", "price": "1234.56", "currency": "UAH"}


def test_price_returns_partner_data(client, monkeypatch):
    """Перевіряє, що /price бере ціну й валюту з відповіді партнера."""
    monkeypatch.setattr(catshop_app.requests, "get", lambda url, timeout: FakePartnerResponse())
    response = client.get("/price/MK-II")
    assert response.status_code == 200
    assert response.get_json() == {
        "sku": "MK-II",
        "price": "1234.56",
        "currency": "UAH",
        "source": f"{catshop_app.PARTNER_URL}/v1/catalog/MK-II",
    }


def test_price_returns_502_when_partner_down(client, monkeypatch):
    """Перевіряє, що недоступний партнер дає 502 з назвою помилки, а не падіння застосунку."""
    def partner_down(url, timeout):
        raise requests.ConnectionError("partner is not there")

    monkeypatch.setattr(catshop_app.requests, "get", partner_down)
    response = client.get("/price/MK-II")
    assert response.status_code == 502
    assert response.get_json()["error"] == "ConnectionError"
