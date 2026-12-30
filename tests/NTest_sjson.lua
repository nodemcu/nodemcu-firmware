local N = ...
N = (N or require "NTest")("sjson")
local sjson = require "sjson"

local function roundtrip(s)
  return sjson.decode(sjson.encode({v = s})).v
end

N.test('encode escapes quotes and backslashes', function()
  ok(eq(sjson.encode({v = 'say "hi"'}), [[{"v":"say \"hi\""}]]))
  ok(eq(sjson.encode({v = [[C:\temp]]}), [[{"v":"C:\\temp"}]]))
  ok(eq(sjson.encode({[ [[a\b]] ] = 1}), [[{"a\\b":1}]]))
end)

N.test('strings survive encode and decode', function()
  for _, s in ipairs({[[\]], [[\\]], [[pa\ss]], [[ends with \]], '\\"', "tab\tnew\nline\\n"}) do
    ok(eq(roundtrip(s), s), s)
  end
end)

N.test('JSON inside JSON', function()
  local inner = sjson.encode({text = 'say "hi"'})
  ok(eq(sjson.decode(roundtrip(inner)).text, 'say "hi"'))
end)

N.test('decode unicode escapes', function()
  local function dec(s) return sjson.decode('["' .. s .. '"]')[1] end
  ok(eq(dec([[\u0041\u00e9\u20ac]]), "A\195\169\226\130\172"))
  ok(eq(dec([[\ud83d\ude00!]]), "\240\159\152\128!"), "surrogate pair")
  ok(eq(dec([[\uD83D\uDE00\ud83d\ude00]]), "\240\159\152\128\240\159\152\128"), "two pairs")
  ok(eq(dec([[\udbff\udfff]]), "\244\143\191\191"), "last code point")
  ok(eq(dec([[\ud83d]]), "?"), "high half alone")
  ok(eq(dec([[\ude00x]]), "?x"), "low half alone")
  ok(eq(dec([[\ud83d\u0041]]), "?A"), "high half and a letter")
  ok(eq(dec([[\ud83d\n]]), "?\n"), "high half and another escape")
end)
