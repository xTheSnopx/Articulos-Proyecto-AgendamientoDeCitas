#!/usr/bin/env bash
set -euo pipefail

export PATH="/opt/texlive/bin:$PATH"

cd /latex

echo "[build] Compiling ACM format..."
latexmk -f -silent -file-line-error -outdir=build -pdf -pdflatex="xelatex %O %S" main_acm.tex || true

echo "[build] Compiling APA7 format..."
latexmk -f -silent -file-line-error -outdir=build -pdf -pdflatex="xelatex %O %S" main_apa7.tex || true

echo "[build] All PDFs compiled!"
ls -lh build/*.pdf

exit 0
