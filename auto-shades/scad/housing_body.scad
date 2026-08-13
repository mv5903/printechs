// Printable wrapper — see housing.scad for the geometry.
// Print front face down: the window aperture and button hole then
// need no supports, and the visible face gets the bed finish.
include <housing.scad>

housing_body();

echo(str("case:           ", case_w, " x ", case_d, " x ", case_h, " mm"));
echo(str("shaft height:   ", shaft_z, " mm (ceiling ", shaft_z_max, ")"));
echo(str("wheel sits:     y ", wheel_y0, " to ", wheel_y1));
echo(str("shaft free:     ", shaft_free, " mm for a ", wheel_h, " mm wheel"));
echo(str("chain clears face by: ", chain_gap, " mm"));
if (shaft_z > shaft_z_max)
    echo("WARNING: motor body fouls the top wall — lower shaft_z.");
if (shaft_free < wheel_h)
    echo(str("WARNING: only ", shaft_free, " mm of shaft past the hub ",
             "face but the wheel is ", wheel_h, " mm. Reduce ",
             "hub_face_t to at least ", shaft_length - wheel_h, "."));
if (chain_gap < 0.8)
    echo(str("WARNING: chain clears the front face by only ",
             chain_gap, " mm. hub_face_t has been thinned too far, ",
             "or flange_height is too small for it."));
