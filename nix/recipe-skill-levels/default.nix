{
  fetchurl,
  luajit,
  runCommand,
  zip,
}:
let
  build = "1.60.1.71139";
  skillLineAbility = fetchurl {
    name = "SkillLineAbility-${build}.csv";
    url = "https://wago.tools/db2/SkillLineAbility/csv?build=${build}";
    hash = "sha256-7NyW/KARpyKBgCsKEObjbbzJwHLC366Ttc6qnzGqdOc=";
  };
in
runCommand "RecipeSkillLevels.zip"
  {
    nativeBuildInputs = [
      luajit
      zip
    ];
  }
  ''
    cp -r ${../../RecipeSkillLevels} RecipeSkillLevels
    chmod -R u+w RecipeSkillLevels
    cp ${../../LICENSE} RecipeSkillLevels/LICENSE
    luajit ${./levels.lua} ${skillLineAbility} > RecipeSkillLevels/Levels.lua
    zip -qr $out RecipeSkillLevels
  ''
