# Auction Prices

Auction house prices for World of Warcraft: Forever, without buttons to press,
so it works the same with a controller.

- **Scanning:** opening the auction house starts a full scan on its own, at
  most once every 15 minutes (the game's limit). The chat says how many items
  were priced, or how old the prices are and when the next scan can run.
- **Tooltips:** every item shows an `Auction` line with how long ago the last
  scan ran and the cheapest buyout per item it found, `no listings` if it
  found none, or a reminder to open the auction house if no scan has run.
- **Disenchanting:** green, blue and purple weapons and armor also show a
  `Disenchant` line: what disenchanting them yields on average, priced at the
  cheapest buyout of each dust, essence, shard and crystal. Results nobody is
  selling are counted as unpriced. The odds are the classic disenchanting
  tables, hardcoded, so the line also shows on the few items that can't be
  disenchanted.
- **Recipes:** in the Professions window, next to `Reagents`, the cost of one
  craft: each reagent's cheapest buyout times the quantity needed. Reagents
  nobody is selling, such as vendor-only ones, are counted as unpriced.
- **Vendor markup:** in the auction house's browse results, left of each
  price, how much more the cheapest listing costs than a vendor pays for the
  item, in green when it costs less. Handy for picking up upgrades you can
  wear and then sell back to a vendor for nearly what you paid. Items vendors
  don't buy show nothing.

Prices are kept per realm, separately for your faction's auction house and the
neutral ones (Booty Bay, Gadgetzan, Everlook), told apart by the auctioneer's
faction. Tooltips add a `Neutral` line once a neutral auction house has been
scanned; recipe costs use only your faction's prices. Each scan replaces the
previous one for that auction house, so an item with no listings at scan time
has no price until it is listed again.
