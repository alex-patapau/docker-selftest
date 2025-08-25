#!/bin/bash
set -e

echo "=== [0] Checking Docker version and service status ==="
docker --version
systemctl is-active docker || { echo "ERROR: Docker service is not running!"; exit 1; }

echo "=== [1] Test: Running hello-world container ==="
docker run --rm hello-world
echo "[OK] hello-world container ran successfully"

echo "=== [2] Test: Network inside container ==="
docker run --rm busybox wget -qO- http://example.com | head -n1
echo "[OK] Container network access works"

echo "=== [3] Test: Building minimal Alpine image ==="
mkdir -p ~/docker-tests/minimal
cat > ~/docker-tests/minimal/Dockerfile <<'EOF'
FROM alpine:3.19
WORKDIR /app
RUN printf "built at: " && date
CMD ["sh", "-c", "echo Runtime OK; uname -a; ls -la /app"]
EOF
docker build -t local/minimal:test ~/docker-tests/minimal
docker run --rm local/minimal:test
echo "[OK] Minimal image built and ran successfully"

echo "=== [4] Test: Building Python-based image ==="
mkdir -p ~/docker-tests/python
cat > ~/docker-tests/python/Dockerfile <<'EOF'
FROM python:3.11-alpine
WORKDIR /app
COPY app.py /app/app.py
CMD ["python", "app.py"]
EOF
cat > ~/docker-tests/python/app.py <<'EOF'
import os, platform
print("Python OK,", platform.python_version())
print("SITE_URL =", os.getenv("SITE_URL", "<not set>"))
open("/logs_test.txt","w").write("logline\n")
EOF
docker build -t local/pycheck:test ~/docker-tests/python
docker run --rm -e SITE_URL="https://example.com/news" local/pycheck:test
echo "[OK] Python image built and executed correctly"

echo "=== [5] Test: Mounting a host volume into container ==="
mkdir -p ~/docker-tests/host-logs
docker run --rm \
  -v ~/docker-tests/host-logs:/logs \
  -e LOG_PATH=/logs/out.log \
  alpine:3.19 sh -c 'date >> ${LOG_PATH:-/logs/out.log} && echo wrote && tail -n1 ${LOG_PATH:-/logs/out.log}'
echo "[OK] Log file written inside mounted volume"
ls -la ~/docker-tests/host-logs && tail -n1 ~/docker-tests/host-logs/out.log

echo "=== [6] Test: Environment variables in container ==="
docker run --rm -e A=1 -e B=2 alpine:3.19 sh -c 'echo A=$A B=$B'
echo "[OK] Environment variables passed successfully"

echo "=== [7] Test: Saving image to tar.gz file ==="
mkdir -p ~/docker-tests/build
docker save local/pycheck:test | gzip > ~/docker-tests/build/pycheck.tar.gz
ls -lh ~/docker-tests/build/pycheck.tar.gz
echo "[OK] Image saved to ~/docker-tests/build/pycheck.tar.gz"

echo "=== [8] Test: Loading image back from archive ==="
docker rmi local/pycheck:test
docker image ls | grep pycheck || echo "Image removed — good"
gunzip -c ~/docker-tests/build/pycheck.tar.gz | docker load
docker run --rm local/pycheck:test
echo "[OK] Image loaded back and runs fine"

echo "=== [9] Checking Docker disk usage ==="
docker system df
df -h /var/lib/docker
echo "[OK] Disk usage check completed"

echo "=== ALL TESTS PASSED SUCCESSFULLY ==="