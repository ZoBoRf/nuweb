@rem https://sourceforge.net/projects/gnuwin32/files/groff/1.20.1/groff-1.20.1-bin.zip
@rem https://teuben.github.io/nemo/man_html/tr2latex.l.html
C:\bin\gnu\groff-1.20.1-bin\bin\tr2latex.exe -m nuweb.1 >nuweb.1.tex
pdflatex nuweb.1.tex
