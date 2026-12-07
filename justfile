set dotenv-load
set shell := ["bash", "-euo", "pipefail", "-c"]

mod tf 'terraform'

alias pc := precommit
alias t := test
alias u := unit
alias l := lint
alias f := fix

# Precommit tasks
[default]
[parallel]
precommit: test lint audit
    #!/usr/bin/env python
    import this

# Run all tests
[group('test')]
[parallel]
test: unit integration

# Unit tests
[group('test')]
unit *args:
    uv run pytest tests/unit/ --durations=10 --cov-report term-missing --cov-fail-under 100 --cov src {{ args }}

# Integration tests
[group('test')]
integration *args:
    if command -v colima > /dev/null; then colima status || colima start; fi
    uv run pytest tests/integration/ -s --durations=10 {{ args }}

# Format & fix code
[group('fix')]
[parallel]
fix: fix-python tf::fmt fix-just

# Format & fix Python code
[group('fix')]
fix-python:
    uv run ruff format .
    uv run ruff check . --fix-only
    uv run ty check --fix

# Format justfile
[group('fix')]
fix-just:
    just --fmt
    just -f terraform/justfile --fmt

# Code quality & security checks
[group('lint')]
[parallel]
lint: lint-code type-checking lint-imports tf::lint audit

# Lint code
[group('lint')]
lint-code:
    uv run ruff format . --check
    uv run ruff check .

# Type checking
[group('lint')]
type-checking:
    uv run ty check

# Lint imports/code structure
[group('lint')]
lint-imports:
    uv run lint-imports --no-logo --show-timings

# Audit for known vulnerabilities
[group('audit')]
[parallel]
audit: audit-py audit-gha

# Audit Python dependencies for known vulnerabilities
[group('audit')]
audit-py:
    uv audit

# Scan GitHub Actions for vulnerabilities
[group('audit')]
audit-gha:
    uv run zizmor -o .

# Run CLI - outputs RSS to stdout
[group('run')]
cli *args:
    uv run cli -vvv {{ args }}

# Run web server
[group('run')]
web:
    ./run.sh

# Check feed is running and returning XML
[group('devops')]
healthcheck url=env('API_URL', 'http://0.0.0.0:8080'):
    @echo "Testing API at: {{ url }}"
    curl -fsSL --retry 5 --retry-delay 5 "{{ url }}" | xmllint --noout -
    @echo "✓ API returned valid XML"

# Query CloudWatch logs for recent Lambda activity
[group('devops')]
logs duration=env('DURATION', '1h'):
    aws logs tail /aws/lambda/rss_aggregator --since "{{ duration }}" --format short

# Build lambda image
[group('devops')]
build image_name=env('IMAGE_NAME', 'deployment_package.zip'):
    rm -rf build/ terraform/"{{ image_name }}"
    uv export --no-dev --no-emit-project --prune boto3 --python 3.15 --format requirements-txt --output-file requirements.txt
    uv pip install -r requirements.txt --no-deps --target build --python 3.15
    cp -r src/rss_agg build/
    cp run.sh build/
    cp feeds.txt build/
    chmod +x build/run.sh
    (cd build && zip -r ../terraform/"{{ image_name }}" .)

# Plan infrastructure changes
[group('devops')]
plan *args: build
    just tf plan {{ args }}

# Push to origin, and monitor CI workflow
[group('ci')]
push workflow=env('WORKFLOW', 'ci.yml'): precommit
    git push
    just _watch-workflow {{ workflow }}

# Run deployment workflow
[confirm("Trigger deployment?")]
[group('devops')]
deploy workflow=env('WORKFLOW', 'cd.yml'):
    gh workflow run "{{ workflow }}"
    just _watch-workflow {{ workflow }}

[private]
_watch-workflow workflow:
    #!/usr/bin/env bash
    sleep 5
    run_id=$(gh run list --workflow="{{ workflow }}" --limit=1 --json databaseId --jq '.[0].databaseId')
    gh run watch "$run_id" --exit-status

# Upload feeds.txt (by default) to the S3 feeds bucket
[group('devops')]
upload-feeds file=env('FEEDS_FILE', 'feeds.txt') bucket=env('BUCKET', 'brunns-rss-agg-feeds') obj=env('OBJECT', 'feeds.txt'):
    aws s3 cp "{{ file }}" s3://"{{ bucket }}"/"{{ obj }}"

# Document test assertions
[group('docs')]
assertion-docs: test
    uv run scripts/assertion_docs.py
    open build/assertion_docs.html
