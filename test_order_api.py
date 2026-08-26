import os

import requests


ORDER_PATH = "/api/orders/ORD-1001"


def test_get_paid_order():
    base_url = os.getenv("BASE_URL")

    assert base_url, (
        "BASE_URL environment variable is not set. "
        "Set BASE_URL before running the test."
    )

    url = f"{base_url.rstrip('/')}{ORDER_PATH}"

    response = requests.get(url, timeout=10)

    assert response.status_code == 200, (
        f"Expected HTTP 200 but received {response.status_code}"
    )

    try:
        response_data = response.json()
    except ValueError as exc:
        raise AssertionError(
            "Expected a valid JSON response body."
        ) from exc

    assert "status" in response_data, (
        "Response body does not contain the required 'status' field."
    )

    assert response_data["status"] == "PAID", (
        f"Expected order status 'PAID' but received "
        f"{response_data['status']!r}"
    )
