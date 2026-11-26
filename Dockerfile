FROM ubuntu:latest

LABEL maintainer="Rob Asher"
LABEL source="https://github.com/deepwoods/nxcloud-docker"
LABEL release-date="2026-11-06"
LABEL version="4.7.5.7"

ARG VERSION=4.7.5.7

# Vendor download hosts, tried in order; the first that has the file wins. The
# vendor has moved its files three times (nxfilter.org/pub, then pub.nxfilter.org,
# now dn1.nxfilter.org), so the older hosts stay as fallbacks. Override at build
# time with: --build-arg VENDOR_BASES="https://host-one https://host-two"
ARG VENDOR_BASES="https://dn1.nxfilter.org https://pub.nxfilter.org https://nxfilter.org/pub"

ENV TZ=${TZ:-Etc/UTC}

RUN apt -y update && apt -y upgrade \
  && apt -y install --no-install-recommends dnsutils iputils-ping tzdata curl openjdk-11-jre-headless \
  # 2. Download using build argument, trying each vendor host in order
  && for base in ${VENDOR_BASES}; do \
       echo "Trying ${base}/nxcloud-${VERSION}.deb"; \
       curl -fL -O "${base}/nxcloud-${VERSION}.deb" && break; \
     done \
  && test -s "nxcloud-${VERSION}.deb" \
  # 3. Install the package
  && apt -y install --no-install-recommends "./nxcloud-${VERSION}.deb" \
  # 4. Clean up unnecessary files and decrease image size
  && apt -y clean autoclean \
  && apt -y autoremove \
  && rm -rf "./nxcloud-${VERSION}.deb" /var/lib/apt /var/lib/dpkg /var/lib/cache /var/lib/log \
  && mkdir -p /nxcloud \
  && echo "${VERSION}" > /nxcloud/version.txt

EXPOSE 53/udp 19004/udp 80 443 19002 19003 19004

CMD ["/nxcloud/bin/startup.sh"]
