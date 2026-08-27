FROM debian:bookworm-slim

# All required Perl modules are available as Debian packages,
# so nothing needs to be compiled from CPAN.
RUN apt-get update && apt-get install -y --no-install-recommends \
        make \
        perl \
        libcurses-perl \
        libdbi-perl \
        libdbd-sqlite3-perl \
        libnet-telnet-perl \
        libio-socket-timeout-perl \
        libwww-perl \
        ca-certificates \
    && rm -rf /var/lib/apt/lists/*

COPY . /usr/src/yfklog
RUN make -C /usr/src/yfklog install DESTDIR=/usr \
    # Default ADIF/export directory inside the persisted data dir instead of /tmp
    && sed -i 's|^directory=/tmp|directory=/home/yfk/.yfklog|' /usr/share/yfklog/config \
    && rm -rf /usr/src/yfklog

RUN useradd -m -u 1000 yfk
USER yfk
WORKDIR /home/yfk

# Config and the SQLite database live in ~/.yfklog — mount a volume here.
VOLUME /home/yfk/.yfklog

ENV TERM=xterm-256color
CMD ["yfk"]
