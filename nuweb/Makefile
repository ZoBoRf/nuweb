CC = gcc

CFLAGS = -g

TARGET = nuweb
VERSION = 1.60

# nuweb binary used to tangle nuweb.w (e.g. make NUWEB=./nuweb.exe on Windows)
NUWEB = ./$(TARGET)

OBJS = main.o pass1.o latex.o html.o output.o input.o scraps.o names.o \
	arena.o global.o

SRCS = main.c pass1.c latex.c html.c output.c input.c scraps.c names.c \
	arena.c global.c

HDRS = global.h

BIBS = litprog.bib master.bib misc.bib

STYS = bibnames.sty html.sty

DIST = Makefile README nuweb.w nuwebsty.w test htdocs nuweb.el \
	$(TARGET)doc.tex $(SRCS) $(HDRS) $(BIBS) $(STYS)

%.tex: %.w
	$(NUWEB) -r $<
	$(NUWEB) -r $<

%: %.tex
	latex2html -split 0 $(basename $<)

%.hw: %.w
	cp $< $@

%.dvi: %.tex
	latex $(basename $<)
	bibtex $(basename $<)
	latex $(basename $<)
	latex $(basename $<)

%.pdf: %.tex
	pdflatex $(basename $<)
	bibtex $(basename $<)
	pdflatex $(basename $<)
	pdflatex $(basename $<)

all:
	$(MAKE) $(TARGET).tex
	$(MAKE) $(TARGET)

tar: $(TARGET)doc.tex
	mkdir $(TARGET)-$(VERSION)
	cp -R $(DIST) $(TARGET)-$(VERSION)
	tar -zcf $(TARGET)-$(VERSION).tar.gz $(TARGET)-$(VERSION)
	rm -rf $(TARGET)-$(VERSION)

distribution: all tar nuweb.pdf nuwebdoc.pdf

$(TARGET)doc.tex: $(TARGET).tex
	sed -e '/^\\ifshowcode$$/,/^\\fi$$/d' $< > $@

check: nuweb
	@n=0; f=0; s=0; \
	for i in test/*/*.sh ; do \
	  echo "Testing $$i"; \
	  sh $$i; \
	  r=$$?; \
	  if test $$r -eq 2; \
	  then echo "         $$i no result" ; s=$$((s+1)); \
	  elif test $$r -ne 0; \
	  then echo "         $$i failed" ; f=$$((f+1)); \
	  fi; \
	  n=$$((n+1)); \
	done; \
	echo "$$n done"; \
	echo "$$f failed"; \
	echo "$$s no result (latex/pdflatex not found?)"; \
	test $$f -eq 0

clean:
	-rm -f *.o *.tex *.log *.dvi *.pdf *~ *.blg *.lint *.bbl

veryclean:
	-rm -f *.o *.c *.h *.tex *.log *.dvi *.pdf *~ *.blg *.lint *.bbl

view:	$(TARGET).dvi
	xdvi $(TARGET).dvi

print:	$(TARGET).dvi
	lpr -d $(TARGET).dvi

lint:
	lint $(SRCS) > nuweb.lint

$(OBJS): global.h

$(TARGET): $(OBJS)
	$(CC) -static -o $(TARGET) $(OBJS)
