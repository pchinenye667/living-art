README — Living Art NFT Smart Contract

Overview

The Living Art NFT Contract is a dynamic, on-chain artwork system written in Clarity.
Each NFT represents a piece of “living art” whose color and shape automatically evolve based on Bitcoin mempool congestion levels.

As BTC network activity increases or decreases, the artwork’s visual traits update to reflect changing blockchain conditions—making the NFT a living snapshot of network sentiment.

This contract is suitable for art experimentation, oracle-powered NFT systems, or real-time visualization projects.

Key Features
🎨 Dynamic NFT Metadata

Artwork traits evolve according to the global mempool congestion value:

Color

0–25: Blue (calm)

26–50: Green (moderate)

51–75: Yellow (busy)

76–100: Red (congested)

Shape

0–33: Circle

34–66: Square

67–100: Spike

🖼️ NFT Minting

Each token minted:

assigns ownership to the caller

sets color/shape based on current congestion

stores creation and last-update block height

updates the incremental ID counter

🔄 Artwork Refresh

A public function allows token owners or DApps to refresh the metadata in response to the latest congestion level.

📊 Mempool Oracle Tracking

A designated contract owner (or future oracle) can push updated congestion levels:

stored in a global variable

logged in a mempool-history map keyed by block height

🔐 Security Controls

Only the contract owner can update congestion values

Token transfers enforce sender authorization

All metadata updates validate token existence

Contract Architecture
Data Variables
Variable	Description
last-token-id	Tracks total supply / last minted ID
mempool-congestion-level	Global mempool congestion (0–100)
Maps
Map	Key	Value
nft-metadata	token-id	owner, color, shape, timestamps
mempool-history	block-height	congestion + timestamp
NFT Definition
(define-non-fungible-token living-art uint)

Public Functions
Mint NFT
(mint)


Mints a new token for the caller, initializes metadata using current congestion.

Transfer NFT
(transfer token-id sender recipient)


Sends an NFT from one principal to another with ownership update.

Update Mempool Congestion
(update-mempool-congestion new-level)


Owner-only. Updates congestion and records a new snapshot.

Refresh Artwork
(refresh-artwork token-id)


Recomputes color + shape based on the latest mempool state.

Read-Only Functions
Function	Description
get-owner	Returns NFT owner
get-artwork-state	Returns full metadata
get-mempool-congestion	Returns current congestion value
get-mempool-history	Fetches historical snapshot
get-last-token-id	Returns supply counter
preview-artwork	Predicts appearance without writing state
Oracle Integration (Future-Ready)

This contract is structured so that an external oracle—such as a Bitcoin mempool watcher—can call update-mempool-congestion to feed real-time data.

How Artwork Evolves

Oracle updates congestion (0–100).

Owners call refresh-artwork or preview via preview-artwork.

Metadata changes on-chain, permanently recorded.

Front-end apps render visuals based on stored states.

Testing Recommendations

Simulate low, medium, and high mempool congestion

Validate metadata transitions

Examine history logs for consistency

Test transfer events with metadata retention