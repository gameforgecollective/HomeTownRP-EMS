# Home Town RP Medical and Roadside Suite

Original, lightweight companion resources for Qbox. Version 0.2.0 adds EMS/hospital check-in, volunteers, certifications, shifts, persistent medical profiles, population-aware NPC calls, treatment grading, local ambulance fallback, and human-first roadside towing.

The suite does not replace `qbx_medical` or `qbx_ambulancejob` and contains no leaked or copied server code or assets.

## Resources

- `hometown_ems_bridge` - permissions, roles, Qbox integration, dispatch, and audit helpers.
- `hometown_ems` - front desk, check-in, field/hospital/command assignments, shifts, and records.
- `hometown_medcalls` - scalable NPC incidents, treatment, rewards, `/localmedic`, and local ambulance transport.
- `hometown_ems_equipment` - secure EMS vehicle lockboxes and certification-aware equipment catalog.
- `hometown_roadside` - human tow priority with a single local AI tow fallback.

## Requirements

`qbx_core`, `qbx_medical`, `qbx_ambulancejob`, `ox_lib`, `ox_target`, `ox_inventory`, and `oxmysql`.

## Install

1. Back up the database and current resources.
2. Import `install/hometown_ems_v0.2.0.sql`.
3. Merge `install/ox_inventory_items.lua` into `ox_inventory/data/items.lua`.
4. Configure every `config.lua`, especially hospital coordinates, job names, fees, vehicle ownership table, and dispatch.
5. Add this order to `server.cfg`:

```cfg
ensure oxmysql
ensure ox_lib
ensure qbx_core
ensure ox_target
ensure ox_inventory
ensure qbx_medical
ensure qbx_ambulancejob

ensure hometown_ems_bridge
ensure hometown_ems
ensure hometown_medcalls
ensure hometown_ems_equipment
ensure hometown_roadside
```

6. Restart and test on staging before production.

## Commands

- `/acceptmed ID` accepts an offered NPC medical call.
- `/localmedic` requests paid local ambulance transport when no human EMS is on duty.
- `/accepttow ID` accepts a roadside cleanup as an on-duty tow/mechanic worker.

## Important integration notes

- `hometown_roadside` never deletes a vehicle found in `Config.OwnershipTable`. Connect an impound adapter for your garage resource to move owned vehicles into impound; until then, owned cleanup fails safely.
- Local medical rescue uses the current official `qbx_medical:client:playerRevived` event only after server-owned eligibility and timing checks.
- Configure the Pillbox example coordinates for your actual MLO.
- Keep `Config.Debug = false` in production.

## Verification status

All Lua files pass static Lua 5.3 syntax parsing and the suite passes artifact/security scanning. A real Qbox/FiveM runtime was not available in the build workspace, so Qbox event integration, entity networking, resmon values, database import, and garage adapters must be verified on a staging server before production.
