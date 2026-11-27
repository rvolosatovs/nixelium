local file = assert(io.open(arg[1]))
local column = {}
local i = 0
for name in file:read("*l"):gmatch("[^,]+") do
  i = i + 1
  column[name] = i
end

local levels = {}
for line in file:lines() do
  local row = {}
  for value in (line .. ","):gmatch("([^,]*),") do row[#row + 1] = value end
  local spell = tonumber(row[column.Spell])
  local yellow = tonumber(row[column.TrivialSkillLineRankLow])
  local grey = tonumber(row[column.TrivialSkillLineRankHigh])
  if grey > 0 and yellow > 0 and yellow <= grey then
    levels[#levels + 1] = string.format("[%d]={%d,%d},", spell, yellow, grey)
  end
end
file:close()

io.write("local _, ns = ...\nns.levels = {\n", table.concat(levels, "\n"), "\n}\n")
