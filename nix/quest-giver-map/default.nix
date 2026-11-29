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
    unzip -q ${questie} 'Questie/Database/Corrections/QuestieQuestBlacklist.lua'
    cp -r ${../../QuestGiverMap} QuestGiverMap
    chmod -R u+w QuestGiverMap
    cp ${../../LICENSE} QuestGiverMap/LICENSE
    luajit ${./hidden.lua} Questie/Database/Corrections/QuestieQuestBlacklist.lua > QuestGiverMap/Hidden.lua
    zip -qr $out QuestGiverMap
  ''
