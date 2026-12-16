# Slika sa nasom skriptom, po uzoru na Dockerfile sa casa 8
FROM alpine:3.25

# Skripta koristi bash, a GNU tar i find umesto skracenih verzija iz busybox-a
RUN apk add --no-cache bash tar findutils

COPY src/log_archive.sh /usr/local/bin/log_archive.sh
RUN chmod +x /usr/local/bin/log_archive.sh

# Logove i arhive dobijamo spolja, kroz volumene
RUN mkdir -p /logs /backups

# ENTRYPOINT se pokrece uvek, a CMD su podrazumevani argumenti
# docker run slika                          -> log_archive.sh -s /logs -b /backups
# docker run slika -s /logs -b /backups -d 3 -> argumenti iz komande zamenjuju CMD
ENTRYPOINT ["/usr/local/bin/log_archive.sh"]
CMD ["-s", "/logs", "-b", "/backups"]
