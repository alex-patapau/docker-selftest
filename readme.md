docker_selftest.sh
## Script `docker_selftest.sh`


### How to run

```bash
nano docker_selftest.sh
# paste script, save with Ctrl+O, exit Ctrl+X
chmod +x docker_selftest.sh
./docker_selftest.sh
```

---

### What this script does

1. **Checks** Docker installation & service.
2. **Runs** a `hello-world` container.
3. **Verifies** network inside a container.
4. **Builds** a minimal `alpine` image and runs it.
5. **Builds** a Python-based image with environment variables.
6. **Tests** mounting a host volume.
7. **Checks** environment variable passing.
8. **Saves** an image to `.tar.gz` and reloads it.
9. **Shows** Docker disk usage.