{
  questie,
  luajit,
  runCommand,
  unzip,
  zip,
}:
runCommand "QuestGiverMap.zip"
  {
    nativeBuildInputs = [
      luajit
      unzip
      zip
    ];
  }
  ''
    unzip -q ${questie} 'Questie/Database/Corrections/*'
    cp -r ${../../QuestGiverMap} QuestGiverMap
    chmod -R u+w QuestGiverMap
    luajit ${./hidden.lua} \
      Questie/Database/Corrections/ContentPhases/ContentPhases.lua \
      Questie/Database/Corrections/ContentPhases/Forever.lua \
      Questie/Database/Corrections/QuestieQuestBlacklist.lua \
      > QuestGiverMap/Hidden.lua
    zip -qr $out QuestGiverMap
  ''
