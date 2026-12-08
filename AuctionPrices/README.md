# Auction Prices

Auction house prices for World of Warcraft: Forever, without buttons to press,
so it works the same with a controller.

- **Scanning:** opening the auction house starts a full scan on its own, at
  most once every 15 minutes (the game's limit). The chat says how many items
  were priced, or how old the prices are and when the next scan can run.
- **Tooltips:** every item shows an `Auction` line with how long ago the last
  scan ran and the cheapest buyout it found for the hovered stack (per item
  times the stack's size, like the sell price), `no listings` if it found
  none, or a reminder to open the auction house if no scan has run.
- **Disenchanting:** green, blue and purple weapons and armor also show a
  `Disenchant` line: what disenchanting them yields on average, priced at the
  cheapest buyout of each dust, essence, shard and crystal. Results nobody is
  selling are counted as unpriced. The odds are the classic disenchanting
  tables, hardcoded, so the line also shows on the few items that can't be
  disenchanted.
- **Recipes:** in the Professions window, next to `Reagents`, the cost of one
  craft: each reagent's cheapest price times the quantity needed, whichever is
  lower of the cheapest buyout and what a merchant charges. Merchant prices are
  learned from the merchants you open, so a vendor reagent is counted as
  unpriced until you've seen it for sale.
- **Browse results:** the auction house's browse list gains two columns at the
  right of the item name. `Markup` is how much more the cheapest listing costs
  than a vendor pays for the item, in green when it costs less: handy for
  picking up upgrades you can wear and then sell back to a vendor for nearly
  what you paid. `Disenchant` is the item's disenchant value, as on its
  tooltip, in green when it is worth more than the cheapest listing. Items
  vendors don't buy, or that don't disenchant, leave the column empty.
- **Deals:** a panel docked to the right of the auction house lists the most
  profitable items of the last scan of that auction house. The `Disenchant`
  tab ranks weapons and armor by their disenchant value minus the cheapest
  listing, the `Markup` tab ranks every item by what a vendor pays minus the
  cheapest listing. `Previous` and `Next` (or the mouse wheel) page through
  the list. Clicking a row searches the auction house for the item; prices
  that search finds update their rows in place, `sold` once nothing is left,
  and the list is ranked again when you reopen it or switch tabs.

Prices are kept per realm, separately for your faction's auction house and the
neutral ones (Booty Bay, Gadgetzan, Everlook), told apart by the auctioneer's
faction. Tooltips add a `Neutral` line once a neutral auction house has been
scanned; recipe costs use only your faction's prices. Each scan replaces the
previous one for that auction house, so an item with no listings at scan time
has no price until it is listed again. Between scans, searching the auction
house updates the prices of the items it finds, and opening an item's listings
updates its price or, once none are left, removes it.
