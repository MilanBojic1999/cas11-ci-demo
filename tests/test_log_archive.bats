#!/usr/bin/env bats

# Testovi za src/log_archive.sh, pokrecemo ih sa: bats tests/

# setup se pokrece pre svakog testa: svaki test dobija svoj prazan privremeni folder
setup() {
    TEST_DIR="$(mktemp -d)"
    TEST_SOURCE="$TEST_DIR/logs"
    TEST_BACKUP="$TEST_DIR/backups"
    mkdir -p "$TEST_SOURCE" "$TEST_BACKUP"

    # Skripta koju testiramo, putanja je u odnosu na folder ovog fajla
    SCRIPT="$BATS_TEST_DIRNAME/../src/log_archive.sh"
}

# teardown se pokrece posle svakog testa, i kad test padne
teardown() {
    rm -rf "$TEST_DIR"
}

@test "Bez -s skripta prijavljuje gresku" {
    run "$SCRIPT"

    [ "$status" -eq 1 ]
    [[ $output == *"folder sa logovima je obavezan"* ]]
}

@test "Arhivira fajlove starije od 7 dana (podrazumevano)" {
    touch -d "10 days ago" "$TEST_SOURCE/stari.log"
    touch -d "2 days ago" "$TEST_SOURCE/novi.log"

    run "$SCRIPT" -s "$TEST_SOURCE" -b "$TEST_BACKUP"

    [ "$status" -eq 0 ]
    # Stari fajl je obrisan, novi je ostao
    [ ! -f "$TEST_SOURCE/stari.log" ]
    [ -f "$TEST_SOURCE/novi.log" ]
    # Stari fajl je u arhivi
    tar -tzf "$TEST_BACKUP"/arhiva_logova_*.tar.gz | grep -q "stari.log"
}

@test "Postuje -d (broj dana)" {
    touch -d "5 days ago" "$TEST_SOURCE/srednji.log"

    run "$SCRIPT" -s "$TEST_SOURCE" -b "$TEST_BACKUP" -d 3

    [ "$status" -eq 0 ]
    [ ! -f "$TEST_SOURCE/srednji.log" ]
}

@test "Ne radi nista ako nema starih fajlova" {
    touch -d "1 day ago" "$TEST_SOURCE/skorasnji.log"

    run "$SCRIPT" -s "$TEST_SOURCE" -b "$TEST_BACKUP" -d 7

    [ "$status" -eq 0 ]
    [[ $output == *"Nema log fajlova"* ]]
    # Fajl je ostao, a folder sa arhivama je prazan
    [ -f "$TEST_SOURCE/skorasnji.log" ]
    [ -z "$(ls -A "$TEST_BACKUP")" ]
}

@test "Ne brise logove ako arhiviranje ne uspe" {
    # root moze da pise i u folder bez prava upisa, pa ovaj test ima smisla samo za obicnog korisnika
    if [[ $EUID -eq 0 ]]; then
        skip "test se ne pokrece kao root"
    fi

    touch -d "10 days ago" "$TEST_SOURCE/stari.log"
    # Folder za arhive bez prava upisa (chmod 555 = r-x za sve), pa tar ne moze da napravi arhivu
    chmod 555 "$TEST_BACKUP"

    run "$SCRIPT" -s "$TEST_SOURCE" -b "$TEST_BACKUP"

    [ "$status" -eq 1 ]
    # Najvaznije: log nije obrisan
    [ -f "$TEST_SOURCE/stari.log" ]
}
