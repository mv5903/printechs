SCAD    := openscad
SRCDIR  := scad
OUTDIR  := stl
PARTS   := drive_wheel housing_body back_plate cord_guide
STLS    := $(addprefix $(OUTDIR)/,$(addsuffix .stl,$(PARTS)))

all: $(STLS)

$(OUTDIR)/%.stl: $(SRCDIR)/%.scad $(SRCDIR)/params.scad
	@mkdir -p $(OUTDIR)
	$(SCAD) -o $@ $<

# Render every part and report whether the mesh is manifold.
# Look for "(manifold)" and "Status: NoError" in the output — that
# combination means it will slice. Anything else will not.
# (OpenSCAD <= 2021 phrased this as "Simple: yes"; both are matched.)
check:
	@for p in $(PARTS); do \
		echo "=== $$p ==="; \
		$(SCAD) -o /tmp/$$p.stl $(SRCDIR)/$$p.scad 2>&1 \
			| grep -E 'ECHO|Simple|manifold|Status|Genus|WARNING|ERROR'; \
	done

clean:
	rm -f $(OUTDIR)/*.stl

.PHONY: all check clean
