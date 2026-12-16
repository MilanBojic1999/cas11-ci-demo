# Čas 11 — CI/CD sa GitHub Actions

Pokazni repozitorijum za čas 11 kursa Šel programiranje.

- `src/log_archive.sh` arhivira `.log` fajlove starije od N dana i briše originale.
- `tests/` su bats testovi za skriptu.
- `.github/workflows/ci.yml` je pipeline koji ih pokreće na svaki push.

Lokalno:

```bash
shellcheck src/*.sh
bats tests/
./src/log_archive.sh -s /putanja/do/logova -d 7 -b ./backups
```
