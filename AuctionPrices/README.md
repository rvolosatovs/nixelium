# Auction Prices

Auction house prices for World of Warcraft: Forever, without buttons to press,
so it works the same with a controller.

- **Scanning:** opening the auction house starts a full scan on its own, at
  most once every 15 minutes (the game's limit). The chat says how many items
  were priced, or how old the prices are and when the next scan can run.
- **Tooltips:** every item with a listing shows an `Auction` line with the
  cheapest buyout per item from the last scan.
- **Recipes:** in the Professions window, next to `Reagents`, the cost of one
  craft: each reagent's cheapest buyout times the quantity needed. Reagents
  nobody is selling, such as vendor-only ones, are counted as unpriced.

Prices are kept per realm and faction. Each scan replaces the previous one, so
an item with no listings at scan time has no price until it is listed again.
