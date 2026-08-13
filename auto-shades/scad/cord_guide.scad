// Chain keeper. Printable wrapper — see housing.scad.
// Print on its back (as modelled): the arc is then a simple
// extrusion with no overhang and the legs are supported.
include <housing.scad>

difference() {
    chain_keeper();
    keeper_screw_clearance();
}

echo(str("keeper rides at r ", keeper_r0, " to ", keeper_r1, " mm"));
echo(str("bead can lift ", keeper_slack,
         " mm before the keeper stops it; it needs ", pocket_r,
         " mm to escape the pocket"));
if (keeper_slack >= pocket_r)
    echo("WARNING: keeper is too far out to retain anything.");
