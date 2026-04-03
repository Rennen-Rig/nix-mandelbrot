rec {
  pkgs = import <nixpkgs>;
  lib = pkgs.lib;
  bultins = lib.builtins;
  pretty_mandel = inputs: builtins.trace (mandelbrot inputs).output { };
  mandelbrot =
    {
      centre ? { },
      resolution ? { },
      scale ? { },
      iterations ? 20,
      inside_char ? " ",
      outside_char ? "█",
    }:

    rec {
      get_or_default =
        attr: default: maybe_has:
        if maybe_has ? "${attr}" then maybe_has."${attr}" else default;

      centre_x = get_or_default "x" (-0.6) centre;
      centre_y = get_or_default "y" 0.0 centre;
      resolution_x = get_or_default "x" 60 resolution;
      resolution_y = get_or_default "y" 40 resolution;
      scale_x = get_or_default "x" 0.04 scale;
      scale_y = get_or_default "y" 0.06 scale;

      x_0 = centre_x - resolution_x * scale_x * 0.5;
      y_0 = centre_y - resolution_y * scale_y * 0.5;

      iterate_cell =
        {
          c_x,
          c_y,
          z_x,
          z_y,
          remaining_iters,
        }:
        (
          if z_x * z_x + z_y * z_y > 199 then
            outside_char
          else

          if remaining_iters == 0 then
            inside_char
          else
            iterate_cell {
              inherit c_x;
              inherit c_y;
              z_x = z_x * z_x - z_y * z_y + c_x;
              z_y = 2 * z_x * z_y + c_y;
              remaining_iters = remaining_iters - 1;
            }

        );
      get_cell_color =
        { x, y }:
        iterate_cell rec {
          c_x = x_0 + x * scale_x;
          c_y = y_0 + y * scale_y;
          z_x = c_x;
          z_y = c_y;
          remaining_iters = iterations;
        };
      make_row =
        pos@{ x, y }:
        if x < resolution_x then
          (get_cell_color pos)
          + make_row {
            x = x + 1;
            inherit y;
          }
        else
          ''

          '';
      make_grid =
        y:
        if y < resolution_y then
          (make_row {
            x = 0;
            inherit y;
          })
          + make_grid (y + 1)
        else
          "";

      output = ''

      ''
      + make_grid 0;
    };
}
