pkgs:
pkgs.runCommand "wow-forever-addons-install-check"
  {
    nativeBuildInputs = [
      pkgs.wow-forever-addons-install
    ];
  }
  ''
    addons=wow/_forever_/Interface/AddOns
    mkdir -p $addons/{Manual,QuestieDB,Removed}
    touch $addons/Manual/Manual.toc $addons/QuestieDB/old.lua $addons/Removed/.nixelium

    if wow-forever-addons-install; then exit 1; fi
    if wow-forever-addons-install missing; then exit 1; fi

    wow-forever-addons-install wow
    test -e $addons/Manual/Manual.toc
    test ! -e $addons/Removed
    test -e wow/_forever_/Interface/AddOns.bak/QuestieDB.*/old.lua

    echo modified >> $addons/QuestieDB/QuestieDB.toc
    touch $addons/QuestieDB/extra.lua
    wow-forever-addons-install wow

    rm -r $addons/Manual
    diff -r $addons ${pkgs.wow-forever-addons}/AddOns
    touch $out
  ''
