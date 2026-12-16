#!/bin/bash

# Deploy nove verzije skripte na VM; pokrece ga GitHub Actions (job deploy u .github/workflows/ci.yml)
# Upotreba: deploy/deploy.sh <slika:verzija>
# Iz okruzenja cita VM_IP, VM_USER, VM_KNOWN_HOSTS i SSH_PRIVATE_KEY

# Prekidamo na prvu gresku, na nepostavljenu promenljivu i na gresku bilo gde u pipe-u
set -euo pipefail

SLIKA="${1:?Upotreba: $0 <slika:verzija>}"

# ${VAR:?poruka} prekida skriptu sa porukom ako promenljiva nije postavljena
: "${VM_IP:?VM_IP nije postavljen (promenljiva okruzenja production)}"
: "${VM_USER:?VM_USER nije postavljen (promenljiva okruzenja production)}"
: "${VM_KNOWN_HOSTS:?VM_KNOWN_HOSTS nije postavljen (promenljiva okruzenja production)}"
: "${SSH_PRIVATE_KEY:?SSH_PRIVATE_KEY nije postavljen (tajna okruzenja production)}"

# Kljuc i poznati kljuc VM-a upisujemo u ~/.ssh runner-a; runner se brise cim se job zavrsi
mkdir -p ~/.ssh
chmod 700 ~/.ssh
echo "$SSH_PRIVATE_KEY" > ~/.ssh/vm_key
chmod 600 ~/.ssh/vm_key
# Zato sto znamo kljuc VM-a unapred, ne treba nam StrictHostKeyChecking=no
echo "$VM_KNOWN_HOSTS" >> ~/.ssh/known_hosts

echo "Deploy slike $SLIKA na $VM_USER@$VM_IP"

# Komande za VM saljemo kroz here-doc; KRAJ je pod navodnicima, pa se nista ne menja ovde, na runner-u
# bash -s -- "$SLIKA": bash na VM-u cita komande sa ulaza, a slika mu je prvi argument ($1)
ssh -i ~/.ssh/vm_key "$VM_USER@$VM_IP" sudo bash -s -- "$SLIKA" << 'KRAJ'
set -euo pipefail
SLIKA="$1"

# Docker instaliramo samo ako ga nema (kao na casu 9)
if ! command -v docker > /dev/null; then
    echo "Instaliram Docker..."
    cloud-init status --wait > /dev/null || true
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -q > /dev/null
    apt-get install -y -q docker.io > /dev/null
fi

echo "Preuzimam $SLIKA"
if ! docker pull -q "$SLIKA"; then
    echo "Slika nije preuzeta; ako je paket na ghcr.io privatan, napravi ga javnim (Package settings)" >&2
    exit 1
fi

mkdir -p /var/log/app /var/backups/app

# Komanda log_archive na VM-u pokrece kontejner sa verzijom koju smo upravo preuzeli
# EOF nije pod navodnicima: $SLIKA se zamenjuje sada, a \$@ ostaje za kasnije
cat > /usr/local/bin/log_archive << EOF
#!/bin/bash
exec docker run --rm -v /var/log/app:/logs -v /var/backups/app:/backups $SLIKA -s /logs -b /backups "\$@"
EOF
chmod +x /usr/local/bin/log_archive

# Arhiviranje svaki dan u 3:00 (cron, cas 5)
echo "0 3 * * * root /usr/local/bin/log_archive >> /var/log/log_archive.log 2>&1" > /etc/cron.d/log_archive

# Pamtimo koja verzija je na VM-u
echo "$SLIKA" > /etc/log_archive.verzija

# Proba: jedan stari log, pokretanje i sadrzaj foldera sa arhivama
touch -d "10 days ago" /var/log/app/proba.log
/usr/local/bin/log_archive
ls -l /var/backups/app
KRAJ

echo "Deploy zavrsen: $SLIKA"
