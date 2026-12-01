CC = gcc

CFLAGS = -g

TARGET = nuweb
VERSION = 1.64-frob.1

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
	latex $(basename $<)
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

tar: $(TARGET)doc.tex nuweb.pdf nuwebdoc.pdf
	-rm -rf $(TARGET)-$(VERSION)
	mkdir $(TARGET)-$(VERSION)
	cp nuweb*.pdf htdocs/
	cp -R $(DIST) $(TARGET)-$(VERSION)
	if [ $$(uname) = Darwin ]; then	\
	  xattr -c -r $(TARGET)-$(VERSION);	\
	fi
	tar -zcf $(TARGET)-$(VERSION).tar.gz $(TARGET)-$(VERSION)
	rm -rf $(TARGET)-$(VERSION)

distribution: all tar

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
	-rm -f *.o *.tex *.log *.dvi *.pdf *~ *.blg *.lint *.bbl *.aux *.brf *.out *.toc

veryclean: clean
	-rm -f *.c *.h

view:	$(TARGET).dvi
	xdvi $(TARGET).dvi

print:	$(TARGET).dvi
	lpr -d $(TARGET).dvi

lint:
	lint $(SRCS) > nuweb.lint

$(OBJS): global.h

$(TARGET): $(OBJS)
	$(CC) -static -o $(TARGET) $(OBJS)
