SCAD    := openscad
SRCDIR  := scad
OUTDIR  := stl
PARTS   := drive_wheel
STLS    := $(addprefix $(OUTDIR)/,$(addsuffix .stl,$(PARTS)))

all: $(STLS)

$(OUTDIR)/%.stl: $(SRCDIR)/%.scad $(SRCDIR)/params.scad
	@mkdir -p $(OUTDIR)
	$(SCAD) -o $@ $<

# Render every part and report whether the mesh is manifold.
# "Simple: yes" means it is. Anything else will not slice.
check:
	@for p in $(PARTS); do \
		echo "=== $$p ==="; \
		$(SCAD) -o /tmp/$$p.stl $(SRCDIR)/$$p.scad 2>&1 \
			| grep -E 'ECHO|Simple|WARNING|ERROR'; \
	done

clean:
	rm -f $(OUTDIR)/*.stl

.PHONY: all check clean
