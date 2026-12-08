# Papirus with its folder icons in an exact accent color.
#
# Papirus only ships named folder colors (via papirus-folders), so this starts
# from the teal set and swaps its three shades for the accent and two darker
# versions of it, at the same ratios teal uses (#16A085 / #12806A / #08382E).
# Everything else is linked from the stock package, so only the folder icons
# take up extra space.
{
  lib,
  runCommandLocal,
  papirus-icon-theme,
  accent, # e.g. "#3AA99F"
}:
let
  hex = lib.toLower (lib.removePrefix "#" accent);
  channel = i: lib.fromHexString (builtins.substring i 2 hex);
  toByte = n: lib.fixedWidthString 2 "0" (lib.toLower (lib.toHexString n));
  shade = factor: lib.concatMapStrings (i: toByte (builtins.floor (factor * channel i))) [ 0 2 4 ];

  front = hex;
  back = shade 0.8;
  dark = shade 0.35;

  base = papirus-icon-theme.override { color = "teal"; };
in
runCommandLocal "papirus-icon-theme-${hex}" { } ''
  src=${base}/share/icons
  dst=$out/share/icons
  mkdir -p $dst

  # Link every file from the stock theme, then put Papirus's own (relative)
  # symlinks back as they were, so folder.svg -> folder-teal.svg and
  # Papirus-Dark/48x48 -> ../Papirus/48x48 resolve inside this package.
  cp -rs $src/. $dst/
  # cp copies the store's read-only directory modes; make them writable
  find $dst -type d -exec chmod u+w {} +
  (cd $src && find . -type l -print0) | (cd $dst && xargs -0 rm -f)
  (cd $src && find . -type l -print0 | xargs -0 cp -P --parents -t $dst)

  # Replace the teal folder icons with recolored copies
  find $dst -path '*/places/*teal*.svg' -type l -lname "$src/*" -print0 |
    while IFS= read -r -d "" f; do
      target=$(readlink "$f")
      rm "$f"
      sed -e 's/#16a085/#${front}/gI' \
          -e 's/#12806a/#${back}/gI' \
          -e 's/#08382e/#${dark}/gI' \
          "$target" > "$f"
    done
''
