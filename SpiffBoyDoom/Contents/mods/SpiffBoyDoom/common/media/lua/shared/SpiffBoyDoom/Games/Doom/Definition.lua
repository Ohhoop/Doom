-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Core"
require "SpiffBoy/Framework/Cartridges"

SpiffBoy.Cartridges.register({
    api = 2,
    id = "Doom",
    item = "SpiffBoyDoom.Cartridge_Doom",
    title = "DOOM",
    mod = SpiffBoyDoom.MOD_ID,
    game = "SpiffBoyDoomGame",
    art = "media/ui/SpiffBoyDoom/Games/Doom/",
    texts = "media/lua/shared/SpiffBoyDoom/Games/Doom/Translate/",
    loot = { weight = 2 },
})
