# OSE Camera Token

Fantasy Grounds Unity extension that makes **Old School Essentials** (revised ruleset, 2026-12-10) use **Token - Camera** (`token3Dflat`) in Camera View.

Camera View in CoreRPG and 5E shows the camera token. OSE shows only the flat token. This extension fixes that without editing `Old School Essentials.pak`.

Fantasy Grounds, CoreRPG, and Old-School Essentials are trademarks of their owners. This extension is an independent workaround.

## Install

1. Download [`OSE_CameraToken.ext`](OSE_CameraToken.ext) from this repository, or from the [v1.0 release](https://github.com/belaevergarden/fg-ose-camera-token/releases).
2. Put it in the Fantasy Grounds `extensions` folder.
3. On the campaign launcher, enable **OSE Camera Token** for the Old School Essentials campaign.
4. Load the campaign as the host.

The ruleset name inside the extension is `Old School Essentials`. It does not load on 5E, CoreRPG, or the older Forge ruleset `OSE2`.

A character already on the map is replaced once when the campaign loads, keeping position, facing, and scale, so `prototype3Dflat` is filled in. A light painted on that token instance may need to be added again. Combat Tracker effects stay on the entry.

## The bug

`Old School Essentials.pak` replaces `linkPCFields()` in `ct/scripts/ct_entry.lua` and does not call `super.linkPCFields()`.

CoreRPG is the only place that copies the camera token onto a PC combatant. `ct/scripts/ct_entry.lua`:

```lua
token.setLink(DB.createChild(nodeChar, "token", "token"));
token3Dflat.setLink(DB.createChild(nodeChar, "token3Dflat", "token"));
```

The hidden control `<htx name="token3Dflat" />` is already inherited from `CoreRPG/ct/ct_host_entry.xml`. 5E keeps the link because its `linkPCFields()` starts with `super.linkPCFields()`.

`CombatRecordManager.handleStandardCombatAddPCToken` copies only `token`. For a PC, `token3Dflat` reaches `combattracker.list` through that window link. `CombatManager.addTokenFromCT` then passes it to `Token.addToken` as `asset3Dflat`, which is stored on the map token as `prototype3Dflat`.

NPCs are unaffected. `handleStandardCombatAdd` copies the whole record with `DB.copyNode`, so an NPC `token3Dflat` is already on the combat entry.

## Ruleset fix

In `ct/scripts/ct_entry.lua`, call the CoreRPG function before the OSE links:

```lua
function linkPCFields()
    super.linkPCFields();

    local nodeChar = link.getTargetDatabaseNode();
    if nodeChar then
        -- existing OSE links
    end
end
```

`super.linkPCFields()` links `name`, `token`, and `token3Dflat`. The OSE lines that set `name` again are harmless.

## Upstream

The revised OSE ruleset ships inside Fantasy Grounds and its source is not in a public Git repository. SmiteWorks has no public ruleset repository, so there is no pull request to open.

The ruleset author tracks this line of work on the Fantasy Grounds forum:

- [OSE 2026 Thread](https://www.fantasygrounds.com/forums/showthread.php?t=88002)

A report ready to paste there is in [UPSTREAM.md](UPSTREAM.md).

## License

[MIT](LICENSE) for this extension.
