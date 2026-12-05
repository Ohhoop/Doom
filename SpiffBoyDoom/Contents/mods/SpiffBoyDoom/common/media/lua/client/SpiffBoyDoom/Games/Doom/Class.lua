-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Core"
require "SpiffBoy/Framework/Cartridges"
require "SpiffBoy/Framework/GameTexts"
require "SpiffBoy/Core/GameBase"

SpiffBoyDoomGame = SpiffBoyGameBase:derive("SpiffBoyDoomGame")

SpiffBoyDoom.Doom = SpiffBoyDoom.Doom or {}
SpiffBoyDoom.Doom.P = SpiffBoyDoom.Doom.P or {}
SpiffBoyDoom.Doom.Render = SpiffBoyDoom.Doom.Render or {}
SpiffBoyDoom.Doom.Screens = SpiffBoyDoom.Doom.Screens or {}

SpiffBoyDoomGame.gameText = SpiffBoy.GameTexts.of("Doom")
SpiffBoyDoomGame.SHADES = SpiffBoy.Cartridges.SHADES
