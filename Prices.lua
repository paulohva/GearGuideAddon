-- Auction house prices from Auctionator, when it is installed and has scanned this realm (as in GoldGuide).
--   ns.HasPrices()   Auctionator present
--   ns.Price(id)     7-day average of Auctionator's history, else its last scan; nil when unknown
--   ns.Money(copper) "12g 34s"
local _, ns = ...

local CALLER = "WellGeared"

local function API()
	return Auctionator and Auctionator.API and Auctionator.API.v1
end

function ns.HasPrices()
	local a = API()
	return a and a.GetAuctionPriceByItemID and true or false
end

local function Call(fn, ...)
	if not fn then return nil end
	local ok, v = pcall(fn, CALLER, ...)
	if ok then return v end
end

local function Mean(id)
	local db = Auctionator and Auctionator.Database
	if not (db and db.GetMeanPrice) then return nil end
	local ok, v = pcall(db.GetMeanPrice, db, tostring(id), 7)
	if ok and type(v) == "number" and v > 0 then return v end
end

function ns.Price(id)
	local a = API()
	if not (a and id) then return nil end
	local last = Call(a.GetAuctionPriceByItemID, id)
	local vendor = Call(a.GetVendorPriceByItemID, id)
	if type(vendor) ~= "number" or vendor <= 0 then vendor = nil end
	if type(last) ~= "number" or last <= 0 then return vendor end
	local price = Mean(id) or last
	if vendor and vendor < price then price = vendor end
	return price
end

function ns.Money(copper)
	copper = math.floor(tonumber(copper) or 0)
	local g = math.floor(copper / 10000)
	local s = math.floor((copper % 10000) / 100)
	local c = copper % 100
	if g > 0 then return s > 0 and string.format("%dg %ds", g, s) or string.format("%dg", g) end
	if s > 0 then return c > 0 and string.format("%ds %dc", s, c) or string.format("%ds", s) end
	return string.format("%dc", c)
end
