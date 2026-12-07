# Items to verify in Xcode (not compilable on Linux)

BitcoinKit is fully tested on Linux (Swift 6.4). `App/` and `Widgets/` were only syntax-checked (`swiftc -parse`).
Check these on the first Xcode build:

- [ ] `xcodegen generate` succeeds and both targets build for the Simulator.
- [ ] `PrivacyInfo.xcprivacy` lands in Copy Bundle Resources for both targets (XcodeGen resource detection).

## Widgets (Task 6)

- [ ] Widget previews render for every family (Price S/M, Blocks S/M, Fees S/M, Dashboard L, Lock price circular/rectangular/inline, Lock fee circular, Lock height circular) in fresh, stale and empty states.
- [ ] Tinted / clear Home Screen modes: accent text uses `.widgetAccentable()`; check contrast.
- [ ] Widget gallery shows the configuration (Currency / Metric) options.
- [ ] `Intents.swift`: `static let description = IntentDescription(...)` is non-optional while `AppIntent.description` is declared `IntentDescription?`. If the gallery/edit sheet shows no description (silent fallback to the default `nil`), change both intents to `static let description: IntentDescription? = IntentDescription("…")`.
- [ ] `Intents.swift`: under Xcode 16+ the AppIntents metadata extractor must accept the generic `SnapshotProvider<Intent>` + custom `SnapshotWidgetIntent` protocol; confirm the build log shows no "appintentsmetadataprocessor" warnings and both intents appear in the edit sheet.
- [ ] `Components.swift` `FeeGrid.row(_:_:)` returns `some View` wrapping a `GridRow`; confirm the four rows align as two columns (if not, change the return type to `GridRow<some View>` or inline the rows).
- [ ] systemSmall Fees widget: header + 4 fee rows + "sat/vB" + stale footer may clip; if so, drop the "sat/vB" line on small (fold into header "Fees (sat/vB)").
- [ ] SF Symbols exist on iOS 18: `gauge.with.dots.needle.33percent`, `clock.badge.exclamationmark`, `tray.full.fill`, `bitcoinsign`, `bitcoinsign.circle(.fill)`, `cube(.fill)`.
- [ ] Swift 6 strict-concurrency warnings in Widgets (target is Swift 5 mode): AppEnum static `let` dictionaries and `SnapshotEntry` Sendability — warnings acceptable, errors not.

## App (Task 7)

- [ ] App: overview loads live data on launch; pull to refresh works; Settings → Test connection shows "OK · NN ms".
- [ ] Changing currency in Settings updates widgets set to "App setting" within a reload.
- [ ] Airplane mode: overview shows the error banner + "Showing cached data."
- [ ] `OverviewView`: `Text("\(b.timestamp, style: .relative) ago")` renders e.g. "4 min ago" (not "4 min ago ago" or a doubled unit); if odd, switch to `Text(b.timestamp, format: .relative(presentation: .named))`.
- [ ] Settings: base URL is saved only via **Done**; swipe-to-dismiss discards edits (currency still saves instantly via `@AppStorage`). Confirm that is acceptable, else add `.interactiveDismissDisabled(baseURLText != AppSettings.shared().baseURL.absoluteString)` or save in `onDisappear`.
- [ ] `OverviewModel.refresh()` now drops calls while one is in flight (`guard !isLoading`). Confirm launch fetches once (`.task` + first `.active`), returning from background refreshes the overview, and that a Settings change made while a refresh is in flight is picked up (onDismiss refresh is dropped if one is running; pull to refresh to recover).
- [ ] Swift 6 strict-concurrency warnings in App (Swift 5 mode): `@State private var model = OverviewModel()` (MainActor init in a View property initializer) — warnings acceptable, errors not.

## Final-review fixes (2026-10-13)

- [ ] Widget gallery (`context.isPreview`) shows sample data; a freshly added widget with no cache shows real data after its first fetch, or "No data yet" offline — never the sample prices.
- [ ] `snapshot(for:in:)` without cache awaits a network load; confirm WidgetKit does not time out the snapshot on a slow network (10 s request timeout x 6 concurrent requests).
- [ ] Lock Screen circular `.height` shows the full number (e.g. "971150"); check it scales legibly with `minimumScaleFactor(0.5)` and is not truncated.
- [ ] Lock Screen rectangular (2026-11 layout): line 1 "₿ €73,541 ▲ 0.39%" fits on the smallest supported iPhone; with a long value (e.g. €100,541 ▼ 12.45%) the change drops to one decimal before anything shrinks, and the price is never truncated. Line 3 "▣ 5 min ago" ticks each minute between reloads and switches to "as of" when stale.
- [ ] Partial refresh (one endpoint failing) shows the error banner in the app with live data; widgets keep the previous section and retry after 5 min.

## v2 redesign (2026-10-15)

CI builds the app for the Simulator and screenshots both tabs; these still need a hands-on check:
- [ ] Charts tab: swipe up/down pages one chart at a time; swipe sideways changes category without fighting the vertical pager.
- [ ] Press and drag on line, band and bar charts shows the readout; it stays inside the card at both edges.
- [ ] Favourites: star toggles, Edit sheet reorders/removes/adds, order survives a relaunch.
- [ ] Pulse cards fold/unfold with animation and remember their state after relaunch.
- [ ] Appearance: Dark (default), Light and System switch live from Settings; System follows Control Centre.
- [ ] Changing the base URL in Settings: Pulse picks it up at once, Charts after a relaunch (shared loader is created once).

## v2.1 fine-tuning (2026-10-15)

CI screenshots cover the three tabs; check these by hand on a device:
- [ ] Heartbeat: a glow sweeps along the line while waiting; it stops in the background and with Reduce Motion on.
- [ ] New block: the line spikes, a ring ripples from the peak, "Block found" shows, the block number rolls and a success haptic plays.
- [ ] Easter egg: tapping the Blockpulse tab 7 times within 3 seconds plays the same animation (from another tab, the first tap counts too).
- [ ] Home: hold and drag a card onto another to reorder; the block header can't move; order survives a relaunch and matches Settings → Card order.
- [ ] Fee tiles: tapping any tile swaps all four between sat/vB and the cost in €/$; Settings → Fee tiles show stays in sync.
- [ ] Charts: hashrate legend chips hide/show Hashrate, Average and Difficulty; with only Difficulty shown, the axis labels hide.
- [ ] Recent blocks chart: block cards scroll sideways inside the vertical pager without fighting it.
- [ ] Settings tab: Appearance changes apply live everywhere, including System after Dark (window style override).
- [ ] Data source: switching between mempool.space and Custom reloads home and charts without a relaunch; Test connection uses the chosen URL; widgets follow.

## v2.2 feedback (2026-10-15)

- [ ] Switching chart periods (Market especially) swaps cleanly: no filled area under the line, no lines morphing; the old period dims while the new one loads.
- [ ] Charts: the next chart's top shows behind the tab bar; swiping up snaps card by card; the last card can still be fully shown.
- [ ] Block found: glow races and shakes along the line, then lights up the whole card (wave, border, shake), number rolls, heavy tap plus success haptic.
- [ ] Brand (D9 board): header shows the symbol without tile, white pulse in dark and ink pulse in light; Settings → About shows the app icon; Home Screen Dark and Tinted icon styles use the supplied variants (long-press Home Screen → Edit → Customize).

## Lock Screen fix
- [ ] Widget gallery shows three circular Lock Screen widgets: Bitcoin price, Fastest fee, Block height.
- [ ] Inline widget next to the date reads "₿ €73,541 · 1.7 sat/vB" in full, in English and Dutch date formats.
- [ ] Price and fee circular widgets side by side on a dark and a light Lock Screen.

## Privacy link
- [ ] Settings, About: "Privacy policy" opens https://blockpul.se/privacy in Safari, in dark and light.
- [ ] App Store Connect, App Privacy: Privacy Policy URL is https://blockpul.se/privacy.

## Explore tab (v3)

CI builds it and the live check hits every Explore endpoint; these need a real iPhone:

- [ ] QR scanner: first tap asks for the camera, a QR code with an address, txid or `bitcoin:` link shows the found card and opens the page; "Scan again" picks up the same code again; "From photo" reads a screenshot of a QR code.
- [ ] QR sheet: "Save to Photos" asks for add-only photo access once and saves the card image; "Share QR" offers Save Image and AirDrop; the code scans back from another phone's camera (transaction codes open mempool.space).
- [ ] Search: typing a partial `bc1q…` shows suggestions after a short pause; Return opens the top row; the paste button pastes without a permission alert.
- [ ] Pulse line opens centred on the heartbeat ("now"); tapping a Recent blocks card on Blockpulse or a block in Charts switches to Search with that block open.
- [ ] `blockpulse://block/840000` opened from Safari or Notes lands on that block in Search.

## v3.1 Explore polish (2026-10-17)

Time these once in a Release build (Edit Scheme → Run → Build Configuration: Release), not only with ⌘R in Debug:

- [ ] Scanner opens full screen, camera live in under 0.5 s, a QR code on another phone's screen reads in under 0.3 s. "Scan again" is instant. Close works; it can't be swiped half away.
- [ ] QR button: sheet appears at once. Save to Photos asks for add-only access the first time; with access off it explains where to turn it on; "Copied" resets after 2 s.
- [ ] Share buttons (address, transaction, block, QR sheet): the share sheet appears in under 0.5 s with the Blockpulse icon and title, and Messages/Mail get the mempool.space link.
- [ ] From photo: a 48 MP photo with a QR code reads in about a second without freezing; picking the same photo twice works.
- [ ] Explore overview: Mempool card (count, vMB ≈ blocks, sat/vB to get in, fee bands), Incoming chart with the dashed block-capacity line, Latest transactions updating every 10 s. Nothing refreshes while a detail page is open (check the network log).
- [ ] "All blocks" tile at the start of the strip (far left, before the oldest mined block) opens the endless list; airplane mode at the end shows "Couldn't load more · Retry".
- [ ] Block page: tapping the arrows quickly walks several blocks, dims the old one while loading, and never shows "Couldn't load this block". Back from a transaction keeps the extra pages and scroll position.
- [ ] Batch transaction with thousands of outputs: "Show 200 more" stays smooth.
- [ ] Pending cubes readable at the lowest fee; cubes grow with large Dynamic Type.

## Pulse line and Search tab (2026-11-08)

Asked by the mempool.space team: the blocks graphic must not look like theirs (no square tiles, no dashed divider) and no "explore" wording.

- [ ] Search tab (was Explore): tab bar and Settings section header say "Search".
- [ ] Pulse line: mined blocks are solid cubes on the left, oldest first; the heartbeat with "now" and minutes since the last block sits in the middle; outlined pending cubes on the right get brighter with higher fees. A new block slides the strip back to "now" unless you are scrolling.
- [ ] Labels fit at the largest Dynamic Type sizes, dark and light.

## Widget freshness (2026-12)

- [ ] Home Screen widgets: header shows "↻ 4m" (fresh), orange clock "25m" after 15 min, clock-alert "14:05" plus dimmed value after 60 min. Check the small Blocks widget header fits ("Latest block" + badge) without truncating the title.
- [ ] Lock Screen rectangular line 3 reads "▣ 4m · ↻ 2m" and fits on the smallest iPhone; after 60 min "as of 14:05" with the price dimmed.
- [ ] The age ticks every minute without a crossfade (`.contentTransition(.identity)`), and the price only animates when it actually changes.
- [ ] Background App Refresh: in Xcode, Debug > Simulate Background Fetch (or `e -l objc -- (void)[[BGTaskScheduler sharedScheduler] _simulateLaunchForTaskWithIdentifier:@"nl.arterion.blockpulse.refresh"]`) refreshes the cache and reloads widgets.
- [ ] With the app open on the Blockpulse tab, widgets pick up a new block or price within a minute after going back to the Home Screen.
