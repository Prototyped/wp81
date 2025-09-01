# syntax=docker/dockerfile:1.3-labs

FROM --platform=${BUILDPLATFORM} docker.io/library/debian:trixie-slim AS staging

RUN set -eux; \
    DEBIAN_FRONTEND=noninteractive; \
    export DEBIAN_FRONTEND; \
    apt -y update; \
    apt -y install 7zip curl; \
    curl -fLSso /var/tmp/corellinux-1.2.iso https://archive.org/download/corel_linux_1.2/corel_linux_1.2.iso; \
    mkdir -p /corel-debs; \
    cd /corel-debs; \
    7z x /var/tmp/corellinux-1.2.iso \
        dists/corellinux-1.2/corel/binary-i386/text/fonts-16_1.0-5.deb \
        dists/corellinux-1.2/corel/binary-i386/text/fonts-69_1.0-4.deb \
        dists/corellinux-1.2/corel/binary-i386/text/fonts-115_1.0-4.deb \
        dists/corellinux-1.2/corel/binary-i386/text/euro-fonts_1.0.deb \
        dists/corellinux-1.2/corel/binary-i386/editors/wp-full_8.1-12_i386.deb; \
    rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/* /var/tmp/corellinux-1.2.iso

FROM --platform=${TARGETPLATFORM} docker.io/debian/eol:slink AS setting_up

COPY --from=staging /corel-debs/ /corel-debs/

RUN --security=insecure set -eux; \
    DEBIAN_FRONTEND=noninteractive; \
    export DEBIAN_FRONTEND; \
    cd /root; \
    apt-get -y update; \
    apt-get -y install groff xbase-clients perl cpp type1inst zlib1g xlib6g xfree86-common libc5 \
        xfonts-base xfonts-100dpi xfonts-75dpi; \
    cd /corel-debs; \
    dpkg -i \
        dists/corellinux-1.2/corel/binary-i386/text/fonts-16_1.0-5.deb \
        dists/corellinux-1.2/corel/binary-i386/text/fonts-69_1.0-4.deb \
        dists/corellinux-1.2/corel/binary-i386/text/fonts-115_1.0-4.deb \
        dists/corellinux-1.2/corel/binary-i386/text/euro-fonts_1.0.deb \
        dists/corellinux-1.2/corel/binary-i386/editors/wp-full_8.1-12_i386.deb; \
    cd /usr/lib/wp8/shbin10; \
    env PATH=$PATH:/usr/X11R6/bin:/usr/lib/wp8/wpbin:/usr/lib/wp8/shbin10 /usr/lib/wp8/shbin10/wpfi; \
    rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/* /corel-debs

FROM --platform=${TARGETPLATFORM} scratch

COPY --from=setting_up / /
COPY --chown=0 --chmod=0755 runxwp.sh /usr/local/bin/runxwp.sh

RUN --security=insecure set -eux; \
    useradd -m -s /bin/bash -c 'Docker user' docker; \
    passwd -d root; \
    passwd -d docker

USER docker
VOLUME /home/docker
ENV PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/X11R6/bin
WORKDIR /home/docker
CMD ["/usr/local/bin/runxwp.sh"]
