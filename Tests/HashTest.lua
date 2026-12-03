local TSM = ... ---@type TSM
local LibTSMUtil = TSM.LibTSMUtil
local Hash = LibTSMUtil:Include("Util.Hash")



-- ============================================================================
-- Tests
-- ============================================================================

TestHash = {}

function TestHash:TestString()
	assertEquals(Hash.Calculate(""), 5381)
	assertEquals(Hash.Calculate("", 100), 100)
	assertEquals(Hash.Calculate("test"), 10381413)
	assertEquals(Hash.Calculate("test", 1000), 15798472)
	assertEquals(Hash.Calculate(string.rep("abc", 99)), 16679063)
	assertEquals(Hash.Calculate({a = 2, b = 3, d = 5, c = 2}), 10461915)
	assertEquals(Hash.Calculate({1, 2}), 6135915)
	assertEquals(Hash.Calculate({1, 2, nil, 3}), 4679602)
	assertEquals(Hash.Calculate(nil), 177590)
end

function TestHash:TestMultiByteString()
	-- In WoW, strlenutf8() counts characters rather than bytes (the test environment defines it as string.len), so use
	-- a real one here to make sure every byte of a string with multi-byte characters is hashed
	local prevStrlenutf8 = strlenutf8
	local continuationBytePattern = "["..string.char(128).."-"..string.char(191).."]"
	strlenutf8 = function(str)
		return #str - select(2, string.gsub(str, continuationBytePattern, ""))
	end
	local e = string.char(195, 169) -- "é" (2 bytes)
	local hash1 = Hash.Calculate(string.rep(e, 8).."a")
	local hash2 = Hash.Calculate(string.rep(e, 8).."b")
	local asciiHash = Hash.Calculate("test")
	strlenutf8 = prevStrlenutf8
	assertNotEquals(hash1, hash2)
	-- Hashes of ASCII strings are unchanged
	assertEquals(asciiHash, 10381413)
end
