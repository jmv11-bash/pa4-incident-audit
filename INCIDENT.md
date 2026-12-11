## Fault 1: Uptime percentage not scaled by 100
Symptom: `uptime_percent` returned a decimal ratio (such as `1.0`, `0.3`, `0.5`, or `0.8`) instead of a percentage (`100.0`, `33.3`, `50.0`, or `77.8`), failing `test_uptime_all_up`, `test_uptime_rounding`, `test_summary_of_sample`, `test_summary_of_the_shipped_log`, and `test_summary_all_up`.
Cause: `uptime_percent` rounded `up / total` directly without multiplying by `100`.
Fix: Updated `uptime_percent` in `linkwatch.py` to return `round((up / total) * 100, 1)`.
Prevent: Add unit tests covering percentage formatting and include a clear example of the returned scale in the function docstring.

## Fault 2: Management port uses wrong seed multiplier
Symptom: `mgmt_port(3)` returned `10803` instead of `9183` for seed `18`, causing `test_port_of_device_3` to fail.
Cause: `mgmt_port` multiplied `SEED` by `100` instead of `10` in `9000 + SEED * 10 + index`.
Fix: Changed `SEED * 100` to `SEED * 10` in `mgmt_port` inside `linkwatch.py`.
Prevent: Keep the port formula documented in the docstring and test `mgmt_port` across multiple indices against the seed formula in CI.

## Fault 3: Average latency divided by all records instead of up devices
Symptom: `summarize` reported `avg_latency_ms` as `10.2` instead of `13.1` on `data/links.log`, failing `test_summary_of_the_shipped_log`.
Cause: `summarize` divided the sum of latencies of `up` devices by `len(records)` (which includes `down` devices) instead of `len(up)`.
Fix: Updated `summarize` in `linkwatch.py` to divide by `len(up)` when `up` is non-empty.
Prevent: Add unit tests specifically testing latency averages when one or more devices are `down`.

## Fault 4: Missing `server.py` copy instruction in `Dockerfile`
Symptom: Building the Docker image and running `server.py` would fail with a missing file error because `server.py` was not placed into `/app`.
Cause: `Dockerfile` copied `linkwatch.py` and `data/` into `/app` but omitted `server.py`.
Fix: Updated the `COPY` instruction in `Dockerfile` to copy both `linkwatch.py` and `server.py` into `./`.
Prevent: Test building and starting the container image in CI to verify all runtime entrypoints exist in `/app`.

## Fault 5: GitHub Actions workflow targets `master` instead of `main`
Symptom: Pushing commits to the `main` branch would not trigger the `push` event in `.github/workflows/ci.yml`.
Cause: The workflow `on.push.branches` filter listed `[master]` instead of `[main]`.
Fix: Changed `branches: [master]` to `branches: [main]` in `.github/workflows/ci.yml`.
Prevent: Standardize default branch names across templates and validate workflow triggers when initializing repositories.

## Fault 6: Jenkins `Test` stage invokes global `pytest` instead of `.venv/bin/pytest`
Symptom: In `Jenkinsfile`, `pytest` was installed into `.venv` during the `Install` stage, but the `Test` stage called `pytest -q` outside `.venv`.
Cause: The `Test` stage command did not reference the virtual environment's `pytest` binary.
Fix: Updated the `Test` stage in `Jenkinsfile` to run `.venv/bin/pytest -q`.
Prevent: Reuse the same virtual environment path variable across `Install` and `Test` stages in the pipeline.

## Fault 7: Invalid string format for `ports` in `compose.yaml`
Symptom: `compose.yaml` defined `ports: "8818:8818"` as a scalar string instead of a sequence of port mappings.
Cause: The `ports` field under the `linkwatch` service was written as a single quoted string rather than a YAML list element (`- "8818:8818"`).
Fix: Reformatted `ports` in `compose.yaml` as a list item `- "8818:8818"`.
Prevent: Run `docker compose config` in CI to validate Compose file schema before merging changes.

## Fault 8: Ansible playbook targets `webservers` instead of `[web]` inventory group
Symptom: Running `ansible/site.yml` against `ansible/inventory.ini` would match zero hosts because the inventory defines `[web]` rather than `[webservers]`.
Cause: `hosts: webservers` in `ansible/site.yml` did not match the `[web]` group defined in `ansible/inventory.ini`.
Fix: Changed `hosts: webservers` to `hosts: web` in `ansible/site.yml`.
Prevent: Run `ansible-playbook --syntax-check` and target-group checks against the inventory in CI.

## Optional
- R1 (`optional/bytown.cfg`): Fixed the `HTTP` service `host_name` from `bytown-web` to `bytown-web-18` so it matches the host object and `Seed` service definition.
- R2 (`optional/events.ndjson`): Verified bulk NDJSON formatting (`index` action lines paired with `id`, `path`, `status`, and `bytes` event documents for `bytown-events`).
- R3 (`optional/QUERIES.md`): Added Elasticsearch `_count` and `_search` `terms` aggregation queries plus the error golden signal for `bytown-events`.

## Optional
- R1 (`optional/bytown.cfg`): Fixed the `HTTP` service `host_name` from `bytown-web` to `bytown-web-18` so it matches the host object and `Seed` service definition.
- R2 (`optional/events.ndjson`): Verified bulk NDJSON formatting (`index` action lines paired with `id`, `path`, `status`, and `bytes` event documents for `bytown-events`).
- R3 (`optional/QUERIES.md`): Added Elasticsearch `_count` and `_search` `terms` aggregation queries plus the error golden signal for `bytown-events`.
