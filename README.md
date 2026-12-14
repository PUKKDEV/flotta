# Tower of Aria

RPG per Roblox a piani: i giocatori scalano una torre leggendaria, un piano alla volta.
Ogni Era della torre è dedicata a una mitologia: si parte dalla **greca**, poi le **asiatiche**
(fino a Sun Wukong, il Re Scimmia, il guerriero più forte) e altre ancora.

**Combattimento:** solo spade, greatsword e magia. Niente armi da fuoco, niente archi.

## Struttura
- `roblox/Piano01_SelveErimanto.lua`: costruisce il Piano 1, "Le Selve d'Erimanto"
  (bosco innevato, arena, spawn, portale sigillato verso il Piano 2).
  In Roblox Studio: View → Command Bar, incolla lo script, Invio, poi salva.

## Organizzazione in Studio
```
Workspace
└── TowerOfAria
    └── Piano01_SelveErimanto
        ├── Terreno     (neve, sentiero)
        ├── Arena       (pavimento, massi, colonne, bracieri)
        ├── Foresta     (abeti)
        ├── Spawn       (SpawnLocation)
        ├── Portale     (pilastri, frontone, Sigillo con attributi Locked / TargetFloor)
        ├── Ambiente    (neve che cade)
        └── Marcatori   (BossSpawn per il Cinghiale d'Erimanto)
```
