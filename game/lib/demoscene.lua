--
-- demoscene.lua
--
-- Copyright (c) 2025 xanthia
--
-- Permission is hereby granted, free of charge, to any person obtaining a copy of
-- this software and associated documentation files (the "Software"), to deal in
-- the Software without restriction, including without limitation the rights to
-- use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies
-- of the Software, and to permit persons to whom the Software is furnished to do
-- so, subject to the following conditions:
--
-- The above copyright notice and this permission notice shall be included in all
-- copies or substantial portions of the Software.
--
-- THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
-- IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
-- FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
-- AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
-- LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
-- OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
-- SOFTWARE.
--

-- required libraries
local json = require("lib.json")
local ansi = require("lib.ansi")

local demoscene = { _version = "0.0.1" }


-- load xtui
local demosceneTitle  = json.decode(love.filesystem.read("xtui/0-demoscene-monochrome.xtui"))
local ansiappsTitle   = json.decode(love.filesystem.read("xtui/0-ansiapps-color.xtui"))
local wireframe_80x25 = json.decode(love.filesystem.read("xtui/0-wireframe_80x25.xtui"))
local wireframe_40x50 = json.decode(love.filesystem.read("xtui/0-wireframe_40x50.xtui"))
local wireframe_12x6_button = json.decode(love.filesystem.read("xtui/0-wireframe_12x6_button.xtui"))
local paintScreen = {
  [1] = json.decode(love.filesystem.read("xtui/0-tpp-paintscreen1.xtui")),
  [2] = json.decode(love.filesystem.read("xtui/0-tpp-paintscreen2.xtui")),
  [3] = json.decode(love.filesystem.read("xtui/0-tpp-paintscreen3.xtui")),
  [4] = json.decode(love.filesystem.read("xtui/0-tpp-paintscreen4.xtui")),
}

-------------------------------------------------------------------------------
-- drawTitleScreen
-- function to display the Title Screen
-------------------------------------------------------------------------------

function demoscene.drawTitleScreen()
  love.graphics.setFont(monoFont)
  ansi.setColor(14,1)
  love.graphics.printf("char size: "..FONT_WIDTH.."x"..FONT_HEIGHT,WIN_OFFSET_X,WIN_OFFSET_Y,FONT_WIDTH*CHARS_ACROSS,"left")
  ansi.setColor(13,1)
  love.graphics.printf("char down: "..CHARS_DOWN .. " char across: " .. CHARS_ACROSS,WIN_OFFSET_X,WIN_OFFSET_Y+(FONT_HEIGHT*1),FONT_WIDTH*CHARS_ACROSS,"left")
  ansi.setColor(10,1)
  love.graphics.print("Screen dimension: "..WIDTH.."x"..HEIGHT.." aspect ratio: "..string.format("%.2f",WIDTH/HEIGHT)..":1",WIN_OFFSET_X,WIN_OFFSET_Y+(FONT_HEIGHT*2))
  ansi.setColor(15,1)
  love.graphics.print(ansiappsTitle,WIN_OFFSET_X,WIN_OFFSET_Y+(FONT_HEIGHT*3))
  ansi.setColor(15,timer[-1])
  love.graphics.print(demosceneTitle,WIN_OFFSET_X,WIN_OFFSET_Y+(FONT_HEIGHT*13))
end


-------------------------------------------------------------------------------
-- drawWireFrame
-- function draw UI wireframe
-------------------------------------------------------------------------------

function demoscene.drawWireFrame()
  love.graphics.setFont(monoFont)
  ansi.setColor(15,1)

  -- main display
--  love.graphics.print(wireframe_80x25,WIN_OFFSET_X+(FONT_WIDTH*0),WIN_OFFSET_Y+(FONT_HEIGHT*0))
--  love.graphics.print(wireframe_80x25,WIN_OFFSET_X+(FONT_WIDTH*0),WIN_OFFSET_Y+(FONT_HEIGHT*25))
--  love.graphics.print(wireframe_80x25,WIN_OFFSET_X+(FONT_WIDTH*80),WIN_OFFSET_Y+(FONT_HEIGHT*0))
--  love.graphics.print(wireframe_80x25,WIN_OFFSET_X+(FONT_WIDTH*80),WIN_OFFSET_Y+(FONT_HEIGHT*25))

  -- // old main display //
  -- love.graphics.print(wireframe_80x25,WIN_OFFSET_X+(FONT_WIDTH*40),WIN_OFFSET_Y+(FONT_HEIGHT*0))
  -- love.graphics.print(wireframe_80x25,WIN_OFFSET_X+(FONT_WIDTH*40),WIN_OFFSET_Y+(FONT_HEIGHT*25))
  -- love.graphics.print(wireframe_40x50,WIN_OFFSET_X+(FONT_WIDTH*0),WIN_OFFSET_Y+(FONT_HEIGHT*0))
  -- love.graphics.print(wireframe_40x50,WIN_OFFSET_X+(FONT_WIDTH*120),WIN_OFFSET_Y+(FONT_HEIGHT*0))
  -- // buttons //
  -- love.graphics.print(wireframe_12x6_button,WIN_OFFSET_X+(FONT_WIDTH*0),WIN_OFFSET_Y+(FONT_HEIGHT*44))
  -- love.graphics.print(wireframe_12x6_button,WIN_OFFSET_X+(FONT_WIDTH*12),WIN_OFFSET_Y+(FONT_HEIGHT*44))
  -- love.graphics.print(wireframe_12x6_button,WIN_OFFSET_X+(FONT_WIDTH*24),WIN_OFFSET_Y+(FONT_HEIGHT*44))
  -- love.graphics.print(wireframe_12x6_button,WIN_OFFSET_X+(FONT_WIDTH*0),WIN_OFFSET_Y+(FONT_HEIGHT*38))
  -- love.graphics.print(wireframe_12x6_button,WIN_OFFSET_X+(FONT_WIDTH*12),WIN_OFFSET_Y+(FONT_HEIGHT*38))
  -- love.graphics.print(wireframe_12x6_button,WIN_OFFSET_X+(FONT_WIDTH*24),WIN_OFFSET_Y+(FONT_HEIGHT*38))
  -- love.graphics.print(wireframe_12x6_button,WIN_OFFSET_X+(FONT_WIDTH*0),WIN_OFFSET_Y+(FONT_HEIGHT*32))
  -- love.graphics.print(wireframe_12x6_button,WIN_OFFSET_X+(FONT_WIDTH*12),WIN_OFFSET_Y+(FONT_HEIGHT*32))
  -- love.graphics.print(wireframe_12x6_button,WIN_OFFSET_X+(FONT_WIDTH*24),WIN_OFFSET_Y+(FONT_HEIGHT*32))
  -- love.graphics.print(wireframe_12x6_button,WIN_OFFSET_X+(FONT_WIDTH*124),WIN_OFFSET_Y+(FONT_HEIGHT*44))
  -- love.graphics.print(wireframe_12x6_button,WIN_OFFSET_X+(FONT_WIDTH*136),WIN_OFFSET_Y+(FONT_HEIGHT*44))
  -- love.graphics.print(wireframe_12x6_button,WIN_OFFSET_X+(FONT_WIDTH*148),WIN_OFFSET_Y+(FONT_HEIGHT*44))
  -- love.graphics.print(wireframe_12x6_button,WIN_OFFSET_X+(FONT_WIDTH*124),WIN_OFFSET_Y+(FONT_HEIGHT*38))
  -- love.graphics.print(wireframe_12x6_button,WIN_OFFSET_X+(FONT_WIDTH*136),WIN_OFFSET_Y+(FONT_HEIGHT*38))
  -- love.graphics.print(wireframe_12x6_button,WIN_OFFSET_X+(FONT_WIDTH*148),WIN_OFFSET_Y+(FONT_HEIGHT*38))
  -- love.graphics.print(wireframe_12x6_button,WIN_OFFSET_X+(FONT_WIDTH*124),WIN_OFFSET_Y+(FONT_HEIGHT*32))
  -- love.graphics.print(wireframe_12x6_button,WIN_OFFSET_X+(FONT_WIDTH*136),WIN_OFFSET_Y+(FONT_HEIGHT*32))
  -- love.graphics.print(wireframe_12x6_button,WIN_OFFSET_X+(FONT_WIDTH*148),WIN_OFFSET_Y+(FONT_HEIGHT*32))

  -- display data
  love.graphics.printf("char down: "..CHARS_DOWN .. " char across: " .. CHARS_ACROSS,WIN_OFFSET_X,WIN_OFFSET_Y+(FONT_HEIGHT*0),FONT_WIDTH*CHARS_ACROSS,"left")
  love.graphics.printf("offset X: "..WIN_OFFSET_X .. " offset Y: " .. WIN_OFFSET_Y,WIN_OFFSET_X,WIN_OFFSET_Y+(FONT_HEIGHT*1),FONT_WIDTH*CHARS_ACROSS,"left")
end



-------------------------------------------------------------------------------
-- drawPaintScreen
-- function to draw the Paint Section
-------------------------------------------------------------------------------

function demoscene.drawPaintScreen()
  love.graphics.setFont(monoFont)
  ansi.setColor(15,1)
  love.graphics.print(paintScreen[1],WIN_OFFSET_X,WIN_OFFSET_Y+(FONT_HEIGHT*0))
  love.graphics.print(paintScreen[2],WIN_OFFSET_X+(FONT_WIDTH*80),WIN_OFFSET_Y+(FONT_HEIGHT*0))
  love.graphics.print(paintScreen[3],WIN_OFFSET_X,WIN_OFFSET_Y+(FONT_HEIGHT*25))
  love.graphics.print(paintScreen[4],WIN_OFFSET_X+(FONT_WIDTH*80),WIN_OFFSET_Y+(FONT_HEIGHT*25))
end


return demoscene
