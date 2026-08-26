# assessment-part-a-part-c
SDET Candidate Screening Exercise - SQL and API Testing


This submission contains three parts of the QA/SDET assessment:

SQL comparison queries

Price changes

New products

Missing products

Status changes

API test cases

Positive testing

Negative testing

Boundary conditions

Authentication/authorization

Response schema and data validation

HTTP status-code behavior

Performance/timeout considerations

API automation

Python

requests

pytest

Configurable BASE_URL

The implementation intentionally avoids inventing API behavior that was not specified by the assessment.

1. SQL Comparison

Objective

Compare the products_yesterday and products_today snapshots using product_id as the comparison key.

Comparison scenarios

Scenario

Approach

Price changes

INNER JOIN + NULL-safe price comparison

New products

Today's table + NOT EXISTS against yesterday

Missing products

Yesterday's table + NOT EXISTS against today

Status changes

INNER JOIN + NULL-safe status comparison

Design Decisions

Price and Status Changes

An INNER JOIN is used because the product must exist in both snapshots before an attribute can be compared.

NULL transitions are explicitly handled because:

NULL <> value

does not evaluate to TRUE in standard SQL.

The logic therefore identifies:

NULL → value

value → NULL

value → different value

while treating:

NULL → NULL

same value → same value

as unchanged.

New Products

products_today is the outer table because the requirement is to identify products introduced in today's snapshot.

NOT EXISTS checks whether the same product_id existed yesterday.

Missing Products

The logic is reversed:

products_yesterday is the outer table.

NOT EXISTS checks whether the same product_id exists today.

This identifies products that disappeared from the current snapshot.

SQL File

The final SQL implementation is provided in:

answer.sql

2. API Test Cases

Endpoint

GET /api/orders/{order_id}

Explicit Happy-Path Requirement

GET /api/orders/ORD-1001

Expected:

HTTP 200

Response status = PAID

Prioritized Test Coverage

The test suite focuses on high-value scenarios rather than adding duplicate tests solely to increase the test count.

Test Area

Purpose

Valid existing order

Validate the primary happy path

Non-existent order ID

Validate unknown-resource handling

Invalid order ID format

Validate path-parameter handling

Authentication/authorization

Validate access control when required by the API contract

Response schema

Validate required fields, structure, and data types

Data integrity

Confirm returned data belongs to the requested order

Boundary order IDs

Validate documented identifier limits

Response time/timeout

Validate agreed performance behavior

Server-side failure

Validate documented resilience/error behavior

Important Contract Principle

The assessment does not define exact negative HTTP status codes or error response bodies.

Therefore, the test cases do not assume values such as:

400
401
403
404
500

unless those values are explicitly defined by the API contract.

For negative scenarios, the expected result is stated generically, for example:

The API handles the invalid request according to the documented API contract.

This avoids creating unsupported requirements.

3. API Automation

Technology

Python 3.x

requests

pytest

Automated Test

The implementation is provided in:

API_Answer.py

The test validates:

GET /api/orders/ORD-1001

and asserts:

HTTP 200
status = PAID

Configuration

The API base URL is not hard-coded.

The test reads:

BASE_URL

from the environment.

Example:

BASE_URL=https://<actual-api-base-url>

The actual URL must be provided by the API/development team or environment configuration.

Why Use an Environment Variable?

Using BASE_URL allows the same test to run against different environments without changing the source code.

For example:

QA    → BASE_URL=<QA URL>
UAT   → BASE_URL=<UAT URL>
STAGE → BASE_URL=<STAGE URL>

No environment-specific URL is embedded in the test.

4. API Automation Behavior

The test performs the following steps:

Read BASE_URL.

Fail clearly if BASE_URL is missing.

Append /api/orders/ORD-1001.

Send a GET request.

Verify HTTP 200.

Parse the response as JSON.

Verify that status exists.

Verify that status equals PAID.

Timeout

The request uses a 10-second timeout:

requests.get(url, timeout=10)

This prevents the test from waiting indefinitely.

The 10-second value is an implementation decision, not an API performance requirement. If the API team provides an SLA, the timeout should be aligned with the documented requirement.

5. Error Handling

The automation provides clear failures for:

Missing BASE_URL

BASE_URL environment variable is not set.

Unexpected HTTP status

Expected HTTP 200 but received <actual status>

Malformed JSON

Expected a valid JSON response body.

Missing response field

Response body does not contain the required 'status' field.

Incorrect business status

Expected order status 'PAID' but received '<actual value>'

This improves failure diagnostics without inventing unsupported API error behavior.

6. Requirements vs. Assumptions

Explicit Requirements

The assessment specifies:

GET /api/orders/ORD-1001

Expected HTTP 200

Expected response status PAID

Python API automation is acceptable

Base URL should be configurable

Information Not Provided

The assessment does not specify:

Authentication mechanism

Required headers

API version

SSL/certificate configuration

Proxy/VPN requirements

Exact negative HTTP status codes

Error response schema

Performance SLA

Order ID length constraints

These should be obtained from the API/development team before implementing corresponding tests.

7. Prerequisites

Install Python dependencies:

python -m pip install requests pytest

The test also requires:

Network access to the API environment

A valid API base URL

Any authentication or network configuration required by the actual environment

No authentication or network configuration is invented in this submission.

8. Running the API Automation

Linux / macOS

export BASE_URL="https://<actual-api-base-url>"
python -m pytest -v API_Answer.py

Or:

BASE_URL="https://<actual-api-base-url>" python -m pytest -v API_Answer.py

Windows PowerShell

$env:BASE_URL="https://<actual-api-base-url>"
python -m pytest -v API_Answer.py

Windows Command Prompt

set BASE_URL=https://<actual-api-base-url>
python -m pytest -v API_Answer.py

Replace <actual-api-base-url> with the environment-specific URL supplied by the API team.

9. Expected Successful Result

When the API is accessible and returns the specified response:

API_Answer.py::test_get_paid_order PASSED

with a summary similar to:

1 passed

If BASE_URL is missing, the test intentionally fails with a clear configuration message.
