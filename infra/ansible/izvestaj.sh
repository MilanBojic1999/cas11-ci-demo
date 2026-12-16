#!/bin/bash

# Izvestaj o stanju sistema i ciscenje starih privremenih fajlova
# Ansible kopira ovu skriptu na VM i tamo je pokrece kao root (vidi miniwebserver_v4.yml)

LOG_FILE="/var/log/izvestaj.log"
TEMP_DIR="/tmp/stari_fajlovi"
CLEANUP_DAYS=7

izvestaj() {
    echo "=== Izvestaj o sistemu $(hostname) ==="
    echo "Vreme: $(date '+%Y-%m-%d %H:%M:%S')"
    echo ""

    echo "## Disk"
    df -h /
    echo ""

    echo "## Memorija"
    free -h
    echo ""

    echo "## Uptime"
    uptime -p
    echo ""

    echo "## Ciscenje foldera $TEMP_DIR"
    mkdir -p "$TEMP_DIR"

    # Za demonstraciju pravimo jedan stari i jedan nov fajl
    touch -d "10 days ago" "$TEMP_DIR/stari.log"
    touch "$TEMP_DIR/novi.log"

    echo "Brisemo fajlove starije od $CLEANUP_DAYS dana:"
    if find "$TEMP_DIR" -type f -mtime +"$CLEANUP_DAYS" -print -delete; then
        echo "Ciscenje zavrseno, ostali su:"
        ls "$TEMP_DIR"
    else
        echo "Ciscenje nije uspelo"
    fi
}

# Sve sto funkcija ispise ide i na ekran i na kraj log fajla
izvestaj | tee -a "$LOG_FILE"
