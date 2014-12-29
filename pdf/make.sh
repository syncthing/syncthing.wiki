#!/bin/bash

file="$1"
base="${file%.*}"

pandoc -f markdown_github-hard_line_breaks -t latex -o "$base.pdf" \
	--latex-engine xelatex \
	--template pdf/template.latex \
	-V geometry:margin=3cm \
	-V fontsize=11pt \
	-V mainfont=raleway-400.ttf \
	-V sansfont=raleway-400.ttf \
	-V boldfont=raleway-700.ttf \
	-V monofont=Inconsolata.otf \
	"$file"

