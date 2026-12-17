# 01 – SimpleStorage

A beginner Solidity contract that stores people and their favourite numbers.

## What it does
- Stores a `Person` (name and favourite number) in an array
- Maps each name to a favourite number for quick lookup
- `addPerson(name, favoriteNumber)` adds a new entry

## Concepts practised
- Structs and dynamic arrays
- Mappings
- Public state variables (auto-generated getters)
- Function parameters and `memory` data location

## Deployment (Sepolia testnet)
| Item | Value |
| --- | --- |
| Contract address | `0x412Da8E5480065C6380378C87EDc1ccf103dE998` |
| Etherscan (verified) | https://sepolia.etherscan.io/address/0x412Da8E5480065C6380378C87EDc1ccf103dE998 |
| Deployment tx | https://sepolia.etherscan.io/tx/0x53ceC559E461c35b3E696b691b7A1158017c5cb1 |
| Solidity version | ^0.8.18 |
| Tools | Remix IDE, MetaMask |

## How to try it
1. Open the contract in Remix (app.remix.live) and compile with Solidity 0.8.18 or newer.
2. Deploy to the Remix VM.
3. Call `addPerson("Dhaval", 786)`.
4. Read `listOfPeople(0)` and `NameToFavoriteNumber("Dhaval")`.

## Known limitations
- Adding the same name twice overwrites the mapping value but adds another array entry.
- No access control, events or input validation (this is a learning exercise).

## Next improvements
- Emit an event when a person is added
- Add tests with Foundry