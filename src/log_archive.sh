#!/bin/bash

# Arhivira .log fajlove starije od N dana u .tar.gz arhivu i brise originale
# Primer: ./log_archive.sh -s /var/log/app -d 7 -b /var/backups/app

# Podrazumevana podesavanja
DAYS=7
BACKUP_DIR="./backups"
SOURCE_DIR=""

usage() {
    echo "Upotreba: $0 -s <folder_sa_logovima> [-d <broj_dana>] [-b <folder_za_arhive>]"
    echo "  -s : folder sa .log fajlovima (obavezno)"
    echo "  -d : arhiviraj fajlove starije od N dana (podrazumevano 7)"
    echo "  -b : folder u koji idu arhive (podrazumevano ./backups)"
    exit 1
}

# Citamo opcije sa komandne linije
while getopts "s:d:b:" opt; do
    case $opt in
        s) SOURCE_DIR="$OPTARG" ;;
        d) DAYS="$OPTARG" ;;
        b) BACKUP_DIR="$OPTARG" ;;
        *) usage ;;
    esac
done

# Provera argumenata
if [[ -z $SOURCE_DIR ]]; then
    echo "Greska: folder sa logovima je obavezan." >&2
    usage
fi

if [[ ! -d $SOURCE_DIR ]]; then
    echo "Greska: folder '$SOURCE_DIR' ne postoji." >&2
    exit 1
fi

mkdir -p "$BACKUP_DIR"

TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
ARCHIVE_PATH="${BACKUP_DIR}/arhiva_logova_${TIMESTAMP}.tar.gz"

# Trazimo .log fajlove starije od DAYS dana
echo "Trazim .log fajlove starije od $DAYS dana u $SOURCE_DIR..."
FILES_TO_ARCHIVE="$(find "$SOURCE_DIR" -name "*.log" -type f -mtime +"$DAYS")"

if [[ -z $FILES_TO_ARCHIVE ]]; then
    echo "Nema log fajlova starijih od $DAYS dana."
    exit 0
fi

# Pakujemo fajlove; sa -T - tar cita spisak fajlova sa standardnog ulaza
echo "Arhiviram fajlove u $ARCHIVE_PATH..."

# Originale brisemo samo ako je arhiviranje uspelo: if direktno proverava izlazni kod tar-a
# ($(...) daje ono sto komanda ispise, a ne njen izlazni kod)
if echo "$FILES_TO_ARCHIVE" | tar -czf "$ARCHIVE_PATH" -T -; then
    echo "Arhiviranje uspesno, brisem originalne fajlove..."
    echo "$FILES_TO_ARCHIVE" | xargs rm
    echo "Gotovo."
else
    echo "Greska: arhiviranje nije uspelo, originalni fajlovi nisu obrisani." >&2
    exit 1
fi
