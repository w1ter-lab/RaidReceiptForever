# Raid Receipt Forever 1.0

A personal consumable receipt for World of Warcraft Forever (Interface 16001). No group installation, combat log, addon messages or automatic shopping.

## Start here

Extract RaidReceiptForever into _forever_/Interface/AddOns. Keep RaidReceiptForever.toc directly inside the addon directory. Reload the UI. Open with /raidreceipt, /rrf or the scroll on the minimap. An existing minimap organizer may collect it. Drag the header, use Settings for scale or type /raidreceipt center.

1. Raids start automatically. Enable dungeons separately. Start records a manual interval anywhere and keeps recording across zones until Finish.
2. On leaving an automatic run the receipt pauses. A matching saved instance lock resumes it. A changed lock on the same map and difficulty starts another eligible run. Without proof, choose Continue or Finish. Finish the previous receipt before manually starting a different run. Death alone never closes it.
3. Click an item to see the unit price, source and uncertainty reasons. Copy opens selectable text for Ctrl+C. Nothing is sent to chat.
4. History cycles through characters, instances and all dates, 7 or 30 days. The signed difference compares confirmed units with the previous matching run in the filtered list. Scroll with the mouse wheel. Deleting a receipt asks for confirmation. Retention defaults to 50 per character and is applied when a receipt is filed.
5. Restock cycles between the last full run, the mean of up to five full runs of the same kind, map and difficulty, and personal targets. Missing items count as zero in the mean. Reserve is added before rounding up. Only an open, freshly checked personal bank reduces purchases. Closed bank figures are dated hints. A dash means no bank observation.
6. In Settings enter an item ID or paste a raw item link. A dragged item can also supply the ID. Track or Exclude overrides automatic detection. Save updates targets and unit prices in copper. Blank keeps a value and zero clears it. Select a saved row to edit it.

## Reading the numbers

A player cast GUID, a unique item spell in the previous inventory and a matching aggregate bag loss must agree within the event batch. Duplicate casts are discarded. Unconfirmed losses (including transfers, missing signals, ambiguous spells and gaps) never enter usage, value or targets. Identical spells across different items, protected data, locked slots, latency and simultaneous restocking can lead to undercounting. Fully offset changes may leave no observable loss. Ammo, recognized class reagents and detected multi-charge items are conservative categories. Only observable unit losses are listed for them. Charge-only changes are not measured.

The first confirmed use freezes the available unit estimate per item. Manual prices take precedence over Auctionator v1 GetAuctionPriceByItemID (version 359). Auctionator supplies no age through this call. Missing prices stay unknown. The subtotal covers only priced lines. Restock uses current prices for the outstanding shopping list. No scans or purchases are started.

Only a personal Repair All tied to the active recording, a prior quote, an exact matching wallet reduction and a cleared repair quote can contribute. Guild payment, individual repairs and unbound or mixed changes are excluded. Zero means no confirmed personal payment.

A full receipt describes the observed interval. It does not certify a boss clear. Login inside an instance, detectable prior progress or a connection gap can mark it partial. Undetectable late joins remain possible. SavedVariables are persisted by WoW on normal logout or reload. A crash can lose changes since the last client save. Character GUIDs isolate histories. No debugging is enabled.

Languages are enUS (also enGB fallback), ruRU, deDE, frFR, esES and ptBR. Game item and zone names follow the client. Translations have not been independently reviewed by native speakers. MIT license.
