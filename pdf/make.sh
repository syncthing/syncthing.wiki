#!/bin/bash

pandoc -f markdown_github -t latex -o Getting-Started.pdf \
	--latex-engine xelatex \
	--template pdf/template.latex \
	-V geometry:margin=3cm \
	-V fontsize=11pt \
	-V mainfont=LinLibertine_R.otf \
	-V boldfont=LinBiolinum_RB.otf \
	-V monofont=Inconsolata.otf \
	Getting-Started.md 

