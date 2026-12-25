# Upstream report

Paste this into the [OSE 2026 Thread](https://www.fantasygrounds.com/forums/showthread.php?t=88002). The revised ruleset is not published as source, so this cannot be a GitHub pull request.

There is a short English version and a Portuguese version.

## English

**Camera View ignores Token - Camera (`token3Dflat`) on PCs**

Ruleset: Old School Essentials (revised), announcement dated 2026-12-10. File `Old School Essentials.pak`.

Camera View in CoreRPG and 5E uses the character field `token3Dflat` (the picture labeled "Token - Camera"). In this ruleset the map token is created with an empty `prototype3Dflat`, so Camera View shows the flat `token` only.

Cause: `ct/scripts/ct_entry.lua` replaces `linkPCFields()` and does not call `super.linkPCFields()`.

CoreRPG links the hidden combat-tracker control to the character sheet:

```lua
token.setLink(DB.createChild(nodeChar, "token", "token"));
token3Dflat.setLink(DB.createChild(nodeChar, "token3Dflat", "token"));
```

That control is declared in CoreRPG `ct/ct_host_entry.xml` as `<htx name="token3Dflat" />` and is still present through `merge="join"`. 5E keeps the link by calling `super.linkPCFields()` at the start of its own `linkPCFields()`.

`CombatRecordManager.handleStandardCombatAddPCToken` copies only `token`. For a PC, `token3Dflat` is written onto `combattracker.list` only by that `setLink`. `CombatManager.addTokenFromCT` then passes `asset3Dflat` into `Token.addToken`. NPCs still work, because `handleStandardCombatAdd` uses `DB.copyNode` and the field comes along with the record.

Observed on a PC entry: `charsheet` had both `token` and `token3Dflat`; `combattracker.list` had `token` and no `token3Dflat`; the image token had `<prototype3Dflat />` empty.

Suggested fix: at the top of OSE `linkPCFields()`, call `super.linkPCFields()`, then keep the existing OSE field links.

Workaround extension, until the ruleset is updated:

https://github.com/belaevergarden/fg-ose-camera-token

## Português

**Camera View ignora Token - Camera (`token3Dflat`) em personagens**

Ruleset: Old School Essentials (revised), anúncio de 2026-12-10, arquivo `Old School Essentials.pak`.

No CoreRPG e no 5E, o Camera View usa o campo `token3Dflat` da ficha (rótulo "Token - Camera"). Neste ruleset o token no mapa nasce com `prototype3Dflat` vazio, então o Camera View mostra só o token plano.

Causa: `ct/scripts/ct_entry.lua` substitui `linkPCFields()` e não chama `super.linkPCFields()`.

O CoreRPG faz o vínculo no Combat Tracker:

```lua
token.setLink(DB.createChild(nodeChar, "token", "token"));
token3Dflat.setLink(DB.createChild(nodeChar, "token3Dflat", "token"));
```

O controle oculto `<htx name="token3Dflat" />` continua na janela, vindo de `CoreRPG/ct/ct_host_entry.xml`. O 5E preserva o vínculo porque `linkPCFields()` começa com `super.linkPCFields()`.

`handleStandardCombatAddPCToken` copia só `token`. Em personagem, `token3Dflat` só chega em `combattracker.list` por esse `setLink`. NPC não quebra, porque `handleStandardCombatAdd` usa `DB.copyNode`.

Correção sugerida: no início de `linkPCFields()` do OSE, chamar `super.linkPCFields()` e manter os vínculos que o OSE já faz.

Extensão que contorna o bug até o ruleset ser atualizado:

https://github.com/belaevergarden/fg-ose-camera-token
