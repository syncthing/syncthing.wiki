FROM debian:jessie
MAINTAINER Jakob Borg <jakob@nym.se>

RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates git pandoc texlive-xetex \
	texlive-fonts-recommended texlive-generic-recommended \
	texlive-latex-recommended lmodern


RUN apt-get clean && rm -rf /var/lib/apt/lists/*

