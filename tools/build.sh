#!/usr/bin/env bash

# Add TeX Live to PATH
export PATH="/opt/texlive/bin:$PATH"

mkdir -p build

# Compile IEEE (biblatex + biber)
echo "[build] Compiling IEEE format..."
latexmk -f -silent -file-line-error -outdir=build -pdf -pdflatex="xelatex %O %S" main_ieee.tex || echo "IEEE compilation had warnings but PDF may have been generated"

# Compile ACM (BibTeX)
echo "[build] Compiling ACM format..."
latexmk -f -silent -file-line-error -outdir=build -bibtex -pdf -pdflatex="xelatex %O %S" main_acm.tex || echo "ACM compilation had warnings but PDF may have been generated"

# Compile APA7 (biblatex + biber)
echo "[build] Compiling APA7 format..."
latexmk -f -silent -file-line-error -outdir=build -pdf -pdflatex="xelatex %O %S" main_apa7.tex || echo "APA7 compilation had warnings but PDF may have been generated"

echo ""
echo "[build] Compilation complete! PDFs generated:"
ls -lh build/*.pdf 2>/dev/null || echo "No PDFs found in build/"

exit 0

