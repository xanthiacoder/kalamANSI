--
-- ansi.lua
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

local ansi = { _version = "0.0.1" }

-------------------------------------------------------------------------------
-- setColor
-- https://github.com/fidian/ansi
-- ansiNum integer 0..15, alpha float 0..1
-- (regular) 0=black, 1=red, 2=green, 3=yellow, 4=blue, 5=magenta, 6=cyan, 7=white
-- (bold) 8=black, 9=red, 10=green, 11=yellow, 12=blue, 13=magenta, 14=cyan, 15=white
-------------------------------------------------------------------------------
local colorTable = {
  [0]  = {0,0,0,1},
  [1]  = {0.6666666666666666,0,0,1},
  [2]  = {0,0.6666666666666666,0,1},
  [3]  = {0.6666666666666666,0.6666666666666666,0,1},
  [4]  = {0,0,0.6666666666666666,1},
  [5]  = {0.6666666666666666,0,0.6666666666666666,1},
  [6]  = {0,0.6666666666666666,0.6666666666666666,1},
  [7]  = {0.6666666666666666,0.6666666666666666,0.6666666666666666,1},
  [8]  = {0.3333333333333333,0.3333333333333333,0.3333333333333333,1},
  [9]  = {1,0.3333333333333333,0.3333333333333333,1},
  [10] = {0.3333333333333333,1,0.3333333333333333,1},
  [11] = {1,1,0.3333333333333333,1},
  [12] = {0.3333333333333333,0.3333333333333333,1,1},
  [13] = {1,0.3333333333333333,1,1},
  [14] = {0.3333333333333333,1,1,1},
  [15] = {1,1,1,1},
}

--- (regular) 0=black, 1=red, 2=green, 3=yellow, 4=blue, 5=magenta, 6=cyan, 7=white, (bold) 8=black, 9=red, 10=green, 11=yellow, 12=blue, 13=magenta, 14=cyan, 15=white
---@param ansiNum number
---@param alpha number
function ansi.setColor(ansiNum,alpha)
  local color = {1,1,1,1}
  if (alpha == nil) or (tonumber(alpha) < 0) or (tonumber(alpha) > 1) then
    alpha = 1
  end
  if (math.floor(tonumber(ansiNum)) >= 0) and (math.floor(tonumber(ansiNum)) <= 15) then
    color = colorTable[math.floor(tonumber(ansiNum))]
  end
  color[4] = tonumber(alpha)
  love.graphics.setColor(color)
end


-------------------------------------------------------------------------------
-- setDimensions
-- detect screen resolution, aspect ratio (fullscreen < 1.5:1, widescreen > 1.5:1)
-- return charHeight, charsAcross, charsDown, windowOffsetX, windowOffsetY
-------------------------------------------------------------------------------

---set font sizing based on zoom choice and screen size, aspect ratio
---@param zoom integer 1 = VGA, 2 = SVGA
---@return integer
---@return integer
---@return integer
---@return integer
---@return integer
function ansi.setDimensions(zoom)
  local width, height = love.graphics.getDimensions()
  local charHeight = 0
  local charWidth = 0
  local charsAcross = 0
  local charsDown = 0
  local windowOffsetX = 0
  local windowOffsetY = 0
  if height > width then
    -- portrait mode detected
    local tempH = height
    local tempW = width
    width = tempH
    height = tempW
  end
  if width/height < 1.5 then
    -- fullscreen aspect ratio detected
    -- size for 30 chars down
    charsDown = 30 * zoom
  else
    -- widescreen aspect ratio detected
    -- size for 25 chars down
    charsDown = 25 * zoom
  end
  charHeight = math.floor(height/charsDown)
  if charHeight % 2 ~= 0 then
    charHeight = charHeight - 1
  end
  windowOffsetY = math.floor((height-(charHeight*charsDown))/2)
  charWidth = math.floor(charHeight/2)
  charsAcross = math.floor(width/charWidth)
  windowOffsetX = math.floor((width-(charWidth*charsAcross))/2)
  return charHeight, charsAcross, charsDown, windowOffsetX, windowOffsetY
end

-------------------------------------------------------------------------------
-- charStr
-- return char string from number 1..255 (number to ASCII char)
-------------------------------------------------------------------------------

---converts a number to ASCII char
---@param x number from 1..255
---@return string
function ansi.charStr(x)
  local charString = " "
  local ascii = {
     [1]="☺",  [2]="☻",  [3]="♥",  [4]="♦",  [5]="♣",  [6]="♠",  [7]="•",  [8]="◘",  [9]="○", [10]="◙",
    [11]="♂", [12]="♀", [13]="♪", [14]="♫", [15]="☼", [16]="►", [17]="◄", [18]="↕", [19]="‼", [20]="¶",
    [21]="§", [22]="▬", [23]="↨", [24]="↑", [25]="↓", [26]="→", [27]="←", [28]="∟", [29]="↔", [30]="▲",
  }
  charString = ascii[x]
  return charString
end

return ansi
