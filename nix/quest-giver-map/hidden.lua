local ids = {}
local modules = {
  Expansions = { Era = 1, Tbc = 2, Wotlk = 3, Cata = 4, MoP = 5, Current = 1 },
  ContentPhases = { activePhases = {} },
}
QuestieLoader = {
  CreateModule = function(_, name) modules[name] = modules[name] or {} return modules[name] end,
  ImportModule = function(_, name) modules[name] = modules[name] or {} return modules[name] end,
}
Questie = { IsForever = true, Debug = function() end }
dofile(arg[1])
local hidden = {}
for id, hide in pairs(modules.QuestieQuestBlacklist:Load()) do
  if hide then hidden[id] = true end
end
for _, extra in ipairs({ modules.QuestieQuestBlacklist.InvasionQuests, modules.QuestieQuestBlacklist.AQWarEffortQuests }) do
  for id in pairs(extra) do hidden[id] = true end
end
hidden[98372] = true
for id in pairs(hidden) do ids[#ids + 1] = id end
table.sort(ids)
io.write("local _, ns = ...\nns.hidden = {\n")
for _, id in ipairs(ids) do io.write("  [", id, "] = true,\n") end
io.write("}\n")
