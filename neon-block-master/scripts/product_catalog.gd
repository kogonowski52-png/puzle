extends RefCounted

const PLUS := "neon_plus"
const RESCUE := "rescue_pack_10_20"
const TACTICAL := "tactical_pack_5_3"
const STARTER := "starter_pack"
const SEASONAL := "seasonal_premium_pack"

const PRODUCTS := {
	PLUS: {"permanent":true,"themes":["cyber_galaxy"],"effects":["nova"]},
	RESCUE: {"boosts":{"hammer":10,"shuffle":20}},
	TACTICAL: {"tactical":{"rotate":5,"undo":3}},
	STARTER: {"permanent":true,"themes":["sapphire"],"name":["Pakiet startowy","Starter pack"],"detail":["Stały motyw Szafir","Permanent Sapphire theme"]},
	"crystals_500": {"crystals":500,"name":["500 kryształów","500 crystals"],"detail":["Waluta na motywy kosmetyczne","Currency for cosmetic themes"]},
	"crystals_1200": {"crystals":1200,"name":["1200 kryształów","1200 crystals"],"detail":["Waluta na motywy kosmetyczne","Currency for cosmetic themes"]},
	"crystals_3500": {"crystals":3500,"name":["3500 kryształów","3500 crystals"],"detail":["Waluta na motywy kosmetyczne","Currency for cosmetic themes"]},
	SEASONAL: {"permanent":true,"themes":["solstice"],"name":["Pakiet Przesilenia","Solstice pack"],"detail":["Stały motyw Przesilenie","Permanent Solstice theme"]},
}
const PREMIUM_THEMES := {
	"prism":{"price":500,"name":["Pryzmat","Prism"]},
	"sapphire":{"price":0,"name":["Szafir","Sapphire"]},
	"solstice":{"price":0,"name":["Przesilenie","Solstice"]},
}
