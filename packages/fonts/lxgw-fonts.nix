{
  lib,
  runCommand,
  texlivePackages,
}:
let
  src = texlivePackages.lxgw-fonts.tex;
in
runCommand "lxgw-fonts-${texlivePackages.lxgw-fonts.version}"
  {
    meta = {
      description = "LXGW CJK font family from CTAN (Song, Hei, Fangsong, Kai)";
      homepage = "https://ctan.org/pkg/lxgw-fonts";
      license = lib.licenses.ofl;
      platforms = lib.platforms.all;
    };
  }
  ''
    install -Dm644 -t $out/share/fonts/truetype/lxgw-fonts \
      ${src}/fonts/truetype/public/lxgw-fonts/*.ttf
  ''
