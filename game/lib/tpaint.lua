--
-- tpaint.lua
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

local tpaint = { _version = "0.0.1" }


-- load xtui
local kmAlphabet = json.decode(love.filesystem.read("xtui/0-keymap-alphabet_40x9.xtui"))


-------------------------------------------------------------------------------
-- drawKeyboard
-- function to display the Title Screen
-------------------------------------------------------------------------------


function tpaint.drawKeyboard(x,y)
  love.graphics.setFont(monoFont)
  ansi.setColor(15,1)
  love.graphics.print(kmAlphabet,FONT_WIDTH*x,FONT_HEIGHT*y)
end


-------------------------------------------------------------------------------
-- newLayer
-- function to create a new text layer with given number of rows and chars
-- and r g b for colours
-------------------------------------------------------------------------------

---@param rows integer
---@param chars integer
---@param r number
---@param g number
---@param b number
---@param fill string
---@return table
function tpaint.newLayer(rows, chars, r, g, b, fill)
  local strlen = rows*(chars+1)*2 -- rows * (chars + 1 \n) * 2
  local layer = {}
  for i = 1,strlen do
    -- if i is odd, fill {0.3333333333333333,0.3333333333333333,0.3333333333333333,1}
    -- if i is even, fill with string char
    if (i % 2 == 0) then
      -- even number
      layer[i] = fill
    else
      -- odd number
      layer[i] = { r , g , b , 1 }
    end
  end
  for i = 1,rows do
    layer[i*((chars*2)+2)] = "\n"
  end
  return layer
end



return tpaint
