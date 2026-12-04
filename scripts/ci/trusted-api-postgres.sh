#!/usr/bin/env bash
# Disposable local test database only. Never consume inherited database settings.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
docker info >/dev/null 2>&1
suffix="$(openssl rand -hex 8)"
container="cyberuday-ci-$suffix"
export POSTGRES_DB="trusted_api_ci_$suffix"
export POSTGRES_USER="ci_test_$suffix"
export POSTGRES_PASSWORD
POSTGRES_PASSWORD="$(openssl rand -hex 32)"
export PGPASSWORD="$POSTGRES_PASSWORD"
if [[ "${GITHUB_ACTIONS:-}" == true ]]; then
  printf '::add-mask::%s\n' "$POSTGRES_PASSWORD"
fi

created=false
cleanup() {
  if [[ "$created" == true ]]; then
    docker rm --force --volumes "$container" >/dev/null
  fi
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

docker run --rm --detach --name "$container" \
  --label cyberuday.task=ci-coverage \
  --publish 127.0.0.1::5432 \
  --env POSTGRES_DB --env POSTGRES_USER --env POSTGRES_PASSWORD \
  postgres:16.8-alpine >/dev/null
created=true

ready=false
for ((attempt=0; attempt<60; attempt++)); do
  if docker exec --env PGPASSWORD "$container" psql --host 127.0.0.1 \
      --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" --tuples-only --no-align \
      --command 'SELECT 1' >/dev/null 2>&1; then
    ready=true
    break
  fi
  sleep 1
done
if [[ "$ready" != true ]]; then
  echo 'Disposable test PostgreSQL did not become ready.' >&2
  exit 1
fi

port="$(docker inspect --format '{{(index (index .NetworkSettings.Ports "5432/tcp") 0).HostPort}}' "$container")"
export CYBER_UDAY_TRUSTED_API_POSTGRES_URL="jdbc:postgresql://127.0.0.1:$port/$POSTGRES_DB"
export CYBER_UDAY_TRUSTED_API_POSTGRES_USERNAME="$POSTGRES_USER"
export CYBER_UDAY_TRUSTED_API_POSTGRES_PASSWORD="$POSTGRES_PASSWORD"

cd "$root/services/trusted-api"
mvn --batch-mode --no-transfer-progress -Pcoverage verify
test -s target/site/jacoco/jacoco.xml
# A green CI run must actually include the opt-in real-engine tests.
python3 - <<'PY'
import xml.etree.ElementTree as ET
from pathlib import Path
reports = Path('target/surefire-reports')
for name, minimum in [('PostgresPersistenceIntegrationTest', 4), ('ReferralPostgresIntegrationTest', 14)]:
    matches = list(reports.glob(f'TEST-*.{name}.xml'))
    if len(matches) != 1:
        raise SystemExit(f'Missing real PostgreSQL report: {name}')
    suite = ET.parse(matches[0]).getroot()
    if int(suite.attrib['tests']) < minimum or any(int(suite.attrib.get(k, 0)) for k in ('skipped', 'failures', 'errors')):
        raise SystemExit(f'Real PostgreSQL tests did not all run successfully: {name}')
print('Real PostgreSQL integration reports verified; JaCoCo XML generated.')
PY
