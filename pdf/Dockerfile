FROM debian:jessie
MAINTAINER Jakob Borg <jakob@nym.se>

RUN apt-get update && apt-get install -y --install-recommends \
        ca-certificates git pandoc texlive-xetex lmodern

RUN apt-get clean && rm -rf /var/lib/apt/lists/*

