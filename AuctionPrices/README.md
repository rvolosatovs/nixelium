# Auction Prices

Auction house prices for World of Warcraft: Forever, with its few buttons on
the auction house's side, so it works the same with a controller.

- **Scanning:** opening an auction house starts a full scan of it, as does
  the `Scan` button in the deals panel, at most once every 15 minutes (the
  game's limit). The game holds back posting auctions until the scan
  finishes, so `Scan when the auction house opens` in the addon's settings
  turns the automatic scan off. The chat says when a scan starts, how many
  items it priced, or how old the prices are and when the next scan can run.
- **Tooltips:** every item shows an `Auction` line with how long ago the last
  scan ran and the cheapest buyout it found for the hovered stack (per item
  times the stack's size, like the sell price, with the per-item price in
  parentheses for stacks of more than one), `no listings` if it found
  none, or a reminder to scan if no scan has run.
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
  profitable items priced at that auction house, by scans and searches. The `Disenchant`
  tab ranks weapons and armor by their disenchant value minus the cheapest
  listing, the `Markup` tab ranks every item by what a vendor pays minus the
  cheapest listing. `Previous` and `Next` (or the mouse wheel) page through
  the list. Clicking a row searches the auction house for the item; prices
  that search finds update their rows in place, `sold` once nothing is left.
  The list is ranked again when you reopen it, switch tabs, scan, or search
  the auction house yourself. A row's search fills Blizzard's browse list,
  which is hidden while an item's listings are open: press `Back` to see it.

Prices are kept per realm, separately for your faction's auction house and the
neutral ones (Booty Bay, Gadgetzan, Everlook), told apart by the auctioneer's
faction. Tooltips add a `Neutral` line once a neutral auction house has been
scanned; recipe costs use only your faction's prices. Each scan replaces the
previous one for that auction house, so an item with no listings at scan time
has no price until it is listed again. Between scans, searching the auction
house updates the prices of the items it finds, and opening an item's listings
updates its price or, once none are left, removes it.
