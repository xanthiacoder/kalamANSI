--- kalamANSI
-- Command Line ANSI Art Drawing App, .kns
-- CLI-ANSI

-- configurations
love.filesystem.setIdentity("kalamansi") -- for R36S file system compatibility
love.mouse.setVisible( false ) -- make mouse cursor invis, use bitmap cursor
love.graphics.setDefaultFilter("nearest", "nearest") -- for nearest neighbour, pixelart style
love.keyboard.setKeyRepeat(false) -- disallows held down key to repeat

-- global libraries
local json = require("lib.json")
local ansi = require("lib.ansi")

https = nil
local overlayStats = require("lib.overlayStats")
local runtimeLoader = require("runtime.loader")

-- GLOBAL CONSTANTS
WIDTH, HEIGHT = love.graphics.getDimensions()
FONT_HEIGHT = 0
CHARS_ACROSS = 0
CHARS_DOWN = 0
WIN_OFFSET_X = 0
WIN_OFFSET_Y = 0
FONT_HEIGHT, CHARS_ACROSS, CHARS_DOWN, WIN_OFFSET_X, WIN_OFFSET_Y = ansi.setDimensions(2) -- setting SVGA
FONT_WIDTH = math.floor(FONT_HEIGHT/2)
FONT = "Mx437_IBM_VGA_8x16.ttf" -- codepage 437, 8x16 px, 80x30 chars (640x480)

-- Global Timers (array number indicates duration, negative indicates fade up and down)
timer = {
  [1]    = 0, -- 1 sec timer going from 0 to 1, then reset to 0 loop
  [-1]   = 0, -- 1 sec timer going 0 to 1 then back down to 0
  [-1.5] = 0, -- state of -1 timer, 0 for rising, 1 for dropping
}


-- Require game-specific code
local demoscene = require("lib.demoscene")
local tpaint = require("lib.tpaint")

-- local Look Up Tables
local colorScale = {
  [1] = 0,
  [2] = 0.111,
  [3] = 0.222,
  [4] = 0.333,
  [5] = 0.444,
  [6] = 0.555,
  [7] = 0.666,
  [8] = 0.777,
  [9] = 0.888,
  [0] = 1,
}

-- Local Variables
local app = {}
app.scene = "wireframe" -- valid are "title", "wireframe", "paint"
app.cursor = "•" -- font glpyh for current cursor mode
app.charX = 0 -- X coordinate based on scaled font
app.charY = 0 -- Y coordinate based on scaled font

local tpLayer = {}
tpLayer[1] = tpaint.newLayer(42,144, 0.333, 0.333, 0.333, "▒") -- test a default layer (50x160 screen fill is 42 rows, 144 chars)

local kDraw = {} -- data store for kalamANSI project
kDraw.canvas = {} -- init screen area for drawing
kDraw.canvas.width = 40
kDraw.canvas.height = 25
kDraw.canvas[1] = tpaint.newLayer(kDraw.canvas.height,kDraw.canvas.width, 0, 0, 0, ".") -- 25 rows, 40 cols (for ansi art 40x25 foreground)
kDraw.canvas[2] = tpaint.newLayer(kDraw.canvas.height,kDraw.canvas.width, 0.333, 0.333, 0.333, "█") -- 25 rows, 40 cols (for ansi art 40x25 background)
kDraw.cmdBuffer = "" -- buffer to store command entry
kDraw.cmdLog = {} -- table of commands used in the project
kDraw.cursor = {} -- coordinates of cursor
kDraw.cursor.x = 1
kDraw.cursor.y = 1
kDraw.mode = "cmd" -- state of current mode: "cmd", "drop", "ink", "type"
kDraw.parseCmd = false -- flag to trigger when to parse the cmdBuffer
kDraw.cmdRun = false -- check if a cmd was run
kDraw.currentChar = "▒" -- set a default char to draw
kDraw.currentR = {} -- table for the R value of FG and BG
kDraw.currentR.FG = 0
kDraw.currentR.BG = 0
kDraw.currentG = {} -- table for the G value of FG and BG
kDraw.currentG.FG = 4
kDraw.currentG.BG = 0
kDraw.currentB = {} -- table for the B value of FG and BG
kDraw.currentB.FG = 0
kDraw.currentB.BG = 0
kDraw.currentFG = {colorScale[kDraw.currentR.FG],colorScale[kDraw.currentG.FG],colorScale[kDraw.currentB.FG],1} -- set a default foreground colour
kDraw.currentBG = {colorScale[kDraw.currentR.BG],colorScale[kDraw.currentB.BG],colorScale[kDraw.currentB.BG],1} -- set a default background colour
kDraw.showRGB = false -- flag to show / hide the RGB keymap
kDraw.showFG_RGB = false -- flag to show / hide RGB values of FG
kDraw.showBG_RGB = false -- flag to show / hide RGB values of BG


-------------------------------------------------------------------------------
-- kalamANSI reserved keyword commands
-------------------------------------------------------------------------------

--- parse CLI entry in the format <cmd> <args>
---@param input string
---@return string
---@return table
local function parseCmd(input)
  local parts = {}
  for token in input:gmatch("%S+") do
    table.insert(parts, tonumber(token) or token)
  end
  return parts[1], {unpack(parts, 2)}
end


-- all the reserved command keyword functions
local command = {
  gotoXY = function(args)
    kDraw.cursor.x = tonumber(args[1])
    kDraw.cursor.y = tonumber(args[2])
    end,
  fillPoint = function(args)
    local position = (args[1] + ((args[2]-1)*(kDraw.canvas.width+1))) * 2
    kDraw.canvas[1][position-1] = kDraw.currentFG
    kDraw.canvas[1][position] = kDraw.currentChar
    kDraw.canvas[2][position-1] = kDraw.currentBG
    kDraw.canvas[2][position] = "█"
    kDraw.cursor.x = tonumber(args[1])
    kDraw.cursor.y = tonumber(args[2])
    end,
  changeInk = function(args)
    kDraw.mode = "ink"
    end,
}



function love.load()
  https = runtimeLoader.loadHTTPS()

  -- load fonts
  monoFont = love.graphics.newFont("fonts/"..FONT, FONT_HEIGHT)


  overlayStats.load() -- Should always be called last
end

function love.draw()

  if app.scene == "title" then
    demoscene.drawTitleScreen()
  elseif app.scene == "paint" then
    demoscene.drawPaintScreen()
    love.graphics.print(tpLayer[1],8*FONT_WIDTH,4*FONT_HEIGHT)

    -- draw mouse position
    ansi.setColor(15,1)
    love.graphics.print(app.cursor,app.charX*FONT_WIDTH,app.charY*FONT_HEIGHT)
    ansi.setColor(14,1)

    love.graphics.print((app.charX) - 7 ..",".. (app.charY) - 3,8*FONT_WIDTH,48*FONT_HEIGHT) -- -7,-3 for drawable area
  elseif app.scene == "wireframe" then
    demoscene.drawWireFrame()
  end


  -- draw kDraw.cmdlog
  if #kDraw.cmdLog > 0 then
    local lines = #kDraw.cmdLog
    local offset = 0
    if lines > 25 then
      offset = lines - 25
    end
    ansi.setColor(10,1)
    for i = #kDraw.cmdLog,(1+offset),-1 do
      love.graphics.print(i.." : "..kDraw.cmdLog[i],0*FONT_WIDTH,(37-(#kDraw.cmdLog-i))*FONT_HEIGHT)
    end
  end

  -- draw cursor coordinates
  ansi.setColor(15,1)
  love.graphics.print(kDraw.cursor.x..","..kDraw.cursor.y,40*FONT_WIDTH,12*FONT_HEIGHT)
  -- love.graphics.print(",",42*FONT_WIDTH,12*FONT_HEIGHT)
  -- love.graphics.print(kDraw.cursor.y,43*FONT_WIDTH,12*FONT_HEIGHT)

  -- draw status bar
  ansi.setColor(15,1)
  love.graphics.print("C:  F:  B:",40*FONT_WIDTH,38*FONT_HEIGHT)
  love.graphics.setColor(kDraw.currentBG)
  love.graphics.print("█",42*FONT_WIDTH,38*FONT_HEIGHT)
  love.graphics.print("█",50*FONT_WIDTH,38*FONT_HEIGHT)
  love.graphics.setColor(kDraw.currentFG)
  love.graphics.print(kDraw.currentChar,42*FONT_WIDTH,38*FONT_HEIGHT)
  love.graphics.print("█",46*FONT_WIDTH,38*FONT_HEIGHT)

  -- draw mode
  ansi.setColor(10,1)
  love.graphics.print(kDraw.mode,76*FONT_WIDTH,38*FONT_HEIGHT)

  -- draw cmd prompt
  ansi.setColor(15,1)
  love.graphics.print("> " .. kDraw.cmdBuffer,40*FONT_WIDTH,39*FONT_HEIGHT)


  -- draw kmAlphabet keyboard
  tpaint.drawKeyboard(40,40)

  -- showRGB if true
  if kDraw.showRGB then
    for i = 1,9 do
      love.graphics.setColor(colorScale[i],0,0,1)
      love.graphics.print("█",(38+(i*4))*FONT_WIDTH,40*FONT_HEIGHT)
      love.graphics.setColor(0,colorScale[i],0,1)
      love.graphics.print("█",(38+(i*4))*FONT_WIDTH,42*FONT_HEIGHT)
      love.graphics.setColor(0,0,colorScale[i],1)
      love.graphics.print("█",(38+(i*4))*FONT_WIDTH,44*FONT_HEIGHT)
    end
    love.graphics.setColor(colorScale[0],0,0,1)
    love.graphics.print("█",78*FONT_WIDTH,40*FONT_HEIGHT)
    love.graphics.setColor(0,colorScale[0],0,1)
    love.graphics.print("█",78*FONT_WIDTH,42*FONT_HEIGHT)
    love.graphics.setColor(0,0,colorScale[0],1)
    love.graphics.print("█",78*FONT_WIDTH,44*FONT_HEIGHT)
    if kDraw.showFG_RGB then
      ansi.setColor(14,1)
      local position = kDraw.currentR.FG
      if position == 0 then position = 10 end
      love.graphics.print("══",(37+(position*4))*FONT_WIDTH,41*FONT_HEIGHT)
      local position = kDraw.currentG.FG
      if position == 0 then position = 10 end
      love.graphics.print("══",(37+(position*4))*FONT_WIDTH,43*FONT_HEIGHT)
      local position = kDraw.currentB.FG
      if position == 0 then position = 10 end
      love.graphics.print("══",(37+(position*4))*FONT_WIDTH,45*FONT_HEIGHT)
    end
    if kDraw.showBG_RGB then
      ansi.setColor(14,1)
      local position = kDraw.currentR.BG
      if position == 0 then position = 10 end
      love.graphics.print("══",(37+(position*4))*FONT_WIDTH,41*FONT_HEIGHT)
      local position = kDraw.currentG.BG
      if position == 0 then position = 10 end
      love.graphics.print("══",(37+(position*4))*FONT_WIDTH,43*FONT_HEIGHT)
      local position = kDraw.currentB.BG
      if position == 0 then position = 10 end
      love.graphics.print("══",(37+(position*4))*FONT_WIDTH,45*FONT_HEIGHT)
    end
  end

  -- draw kDraw Canvas (on right window)
--  love.graphics.print(kDraw.canvas[2],80*FONT_WIDTH,0*FONT_HEIGHT) -- background
--  love.graphics.print(kDraw.canvas[1],80*FONT_WIDTH,0*FONT_HEIGHT) -- foreground

  -- draw kDraw Canvas (on left window to simulate phone portrait mode)
  ansi.setColor(15,1)
  love.graphics.print(kDraw.canvas[2],40*FONT_WIDTH,13*FONT_HEIGHT) -- background
  love.graphics.print(kDraw.canvas[1],40*FONT_WIDTH,13*FONT_HEIGHT) -- foreground


  -- draw blinking cursor
  ansi.setColor(11,timer[-1]) -- yellow, pulsing
  love.graphics.print("▒",(39+kDraw.cursor.x)*FONT_WIDTH,(12+kDraw.cursor.y)*FONT_HEIGHT)

  -- draw mouse cursor
  ansi.setColor(11,1) -- yellow, solid color
  love.graphics.print(app.charX..","..app.charY,70*FONT_WIDTH,12*FONT_HEIGHT)
  love.graphics.print("∙",(app.charX)*FONT_WIDTH,(app.charY)*FONT_HEIGHT)

  -- draw number of commands logged
    ansi.setColor(12,1) -- yellow, solid color
    love.graphics.print(#kDraw.cmdLog,76*FONT_WIDTH,12*FONT_HEIGHT)

  -- overlayStats.draw() -- Should always be called last
end

function love.update(dt)

  -- update FG and BG color
  kDraw.currentFG = {colorScale[kDraw.currentR.FG],colorScale[kDraw.currentG.FG],colorScale[kDraw.currentB.FG],1} -- set a default foreground colour
  kDraw.currentBG = {colorScale[kDraw.currentR.BG],colorScale[kDraw.currentB.BG],colorScale[kDraw.currentB.BG],1} -- set a default background colour

  -- check for when primary mouse button is down
  if love.mouse.isDown(1) and kDraw.mode == "ink" then
    if (kDraw.cursor.x ~= app.charX - 39) or (kDraw.cursor.y ~= app.charY - 12) then
      kDraw.cmdBuffer = "fillPoint ".. app.charX - 39 .. " " .. app.charY - 12
      kDraw.parseCmd = true
    end
  end

  -- parse cmdBuffer
  if kDraw.parseCmd == true then
    kDraw.cmdRun = false
    -- reset flag
    kDraw.parseCmd = false
    -- do the stuff in cmdBuffer
    local cmd, args = parseCmd(kDraw.cmdBuffer) -- parse cmdBuffer

    if cmd == "changeInk" then
      local handler = command[cmd]
      handler(args)
      kDraw.cmdRun = true
    end

    if cmd == "fillPoint" then
      if tonumber(args[1]) and tonumber(args[2]) then
        -- 2 numbers detected
        if tonumber(args[1]) > 0 and tonumber(args[1]) < kDraw.canvas.width+1
        and tonumber(args[2]) > 0 and tonumber(args[2]) < kDraw.canvas.height+1 then
          local handler = command[cmd]
          handler(args)
          kDraw.cmdRun = true
          handler = command["gotoXY"]
          handler(args)
        end
      end
    end

    if cmd == "gotoXY" then
      if tonumber(args[1]) and tonumber(args[2]) then
        -- 2 numbers detected
        if tonumber(args[1]) > 0 and tonumber(args[1]) < kDraw.canvas.width+1
        and tonumber(args[2]) > 0 and tonumber(args[2]) < kDraw.canvas.height+1 then
          local handler = command[cmd]
          handler(args)
          kDraw.cmdRun = true
        end
      end
    end

    if kDraw.cmdRun == true then
      kDraw.cmdLog[#kDraw.cmdLog+1] = kDraw.cmdBuffer
    else
      kDraw.cmdLog[#kDraw.cmdLog+1] = kDraw.cmdBuffer .. ": error!"
    end
    -- clear cmdBuffer
    kDraw.cmdBuffer = ""
  end

  -- expand keyboard shortcuts
  if kDraw.cmdBuffer == "gx " then
    kDraw.cmdBuffer = "gotoXY "
  end
  if kDraw.cmdBuffer == "fp " then
    kDraw.cmdBuffer = "fillPoint "
  end
  if kDraw.cmdBuffer == "ci" then
    kDraw.cmdBuffer = "changeInk"
  end


  -- charX and charY update by mouse
  app.charX = math.floor(love.mouse.getX()/FONT_WIDTH)
  app.charY = math.floor(love.mouse.getY()/FONT_HEIGHT)

  -- rising timers (1 second)
  timer[1] = timer[1] + dt
  if timer[1] >= 1 then
    timer[1] = 0 -- reset
  end

  -- bouncing timers
  if timer[-1.5] == 0 then -- rising
    timer[-1] = timer[-1] + dt
    if timer[-1] >= 1 then
      timer[-1.5] = 1 -- set -1 to drop
      timer[-1] = timer[-1] - (dt*2)
    end
  else -- dropping
    timer[-1] = timer[-1] - dt
    if timer[-1] <= 0 then
      timer[-1.5] = 0 -- set -1 to rise
      timer[-1] = timer[-1] + (dt*2)
    end
  end


  -- overlayStats.update(dt) -- Should always be called last
end

function love.keypressed(key, scancode, isrepeat)
  if scancode == "escape" and love.system.getOS() ~= "Web" then
    if kDraw.mode ~= "cmd" then
      kDraw.mode = "cmd"
    else
      love.event.quit()
    end
  elseif scancode == "return" then
    if kDraw.cmdBuffer ~= "" then
      -- parse command buffer
      kDraw.parseCmd = true
    else
      -- draw current char and background at cursor
      kDraw.cmdBuffer = "fillPoint ".. kDraw.cursor.x .. " " .. kDraw.cursor.y
      kDraw.parseCmd = true
    end
  elseif scancode == "space" then
    kDraw.cmdBuffer = kDraw.cmdBuffer .. " "
  elseif scancode == "tab" then
    -- do tab stuff
  elseif scancode == "capslock" then
    -- do capslock stuff
  elseif scancode == "lshift" then
    -- do left shift stuff
  elseif scancode == "rshift" then
    -- do right shift stuff
  elseif scancode == "backspace" then
    -- do backspace stuff
  elseif scancode == "lgui" or scancode == "rgui" then
    -- do Fn stuff
  elseif scancode == "lalt" or scancode == "ralt" then
    -- do alt stuff
  elseif scancode == "lctrl" or scancode == "rctrl" then
    -- do ctrl stuff
  elseif scancode == "up" then
    -- do UP stuff
    if kDraw.cursor.y > 1 then
      kDraw.cmdBuffer = "gotoXY ".. kDraw.cursor.x .. " " .. kDraw.cursor.y - 1
      kDraw.parseCmd = true
    end
  elseif scancode == "down" then
    -- do DOWN stuff
    if kDraw.cursor.y < kDraw.canvas.height then
      kDraw.cmdBuffer = "gotoXY ".. kDraw.cursor.x .. " " .. kDraw.cursor.y + 1
      kDraw.parseCmd = true
    end
  elseif scancode == "left" then
    -- do LEFT stuff
    if kDraw.cursor.x > 1 then
      kDraw.cmdBuffer = "gotoXY ".. kDraw.cursor.x - 1 .. " " .. kDraw.cursor.y
      kDraw.parseCmd = true
    end
  elseif scancode == "right" then
    -- do RIGHT stuff
    if kDraw.cursor.x < kDraw.canvas.width then
      kDraw.cmdBuffer = "gotoXY ".. kDraw.cursor.x + 1 .. " " .. kDraw.cursor.y
      kDraw.parseCmd = true
    end
  elseif string.byte(scancode) > 47 and string.byte(scancode) < 58 then -- number keys
    if kDraw.showFG_RGB then
      -- do stuff when picking FG RGB
      if scancode == "1" then
        kDraw.currentR.FG = 1
      elseif scancode == "2" then
        kDraw.currentR.FG = 2
      elseif scancode == "3" then
        kDraw.currentR.FG = 3
      elseif scancode == "4" then
        kDraw.currentR.FG = 4
      elseif scancode == "5" then
        kDraw.currentR.FG = 5
      elseif scancode == "6" then
        kDraw.currentR.FG = 6
      elseif scancode == "7" then
        kDraw.currentR.FG = 7
      elseif scancode == "8" then
        kDraw.currentR.FG = 8
      elseif scancode == "9" then
        kDraw.currentR.FG = 9
      elseif scancode == "0" then
        kDraw.currentR.FG = 0
      end
    elseif kDraw.showBG_RGB then
      -- do stuff when picking BG RGB
      if scancode == "1" then
        kDraw.currentR.BG = 1
      elseif scancode == "2" then
        kDraw.currentR.BG = 2
      elseif scancode == "3" then
        kDraw.currentR.BG = 3
      elseif scancode == "4" then
        kDraw.currentR.BG = 4
      elseif scancode == "5" then
        kDraw.currentR.BG = 5
      elseif scancode == "6" then
        kDraw.currentR.BG = 6
      elseif scancode == "7" then
        kDraw.currentR.BG = 7
      elseif scancode == "8" then
        kDraw.currentR.BG = 8
      elseif scancode == "9" then
        kDraw.currentR.BG = 9
      elseif scancode == "0" then
        kDraw.currentR.BG = 0
      end
    else
      -- catch all, append cmdBuffer
      kDraw.cmdBuffer = kDraw.cmdBuffer .. scancode
    end
  elseif string.byte(scancode) > 96 and string.byte(scancode) < 123 then -- uppercase alphabet
    if kDraw.showFG_RGB then
      -- do stuff when picking FG RGB
      if scancode == "q" then
        kDraw.currentG.FG = 1
      elseif scancode == "w" then
        kDraw.currentG.FG = 2
      elseif scancode == "e" then
        kDraw.currentG.FG = 3
      elseif scancode == "r" then
        kDraw.currentG.FG = 4
      elseif scancode == "t" then
        kDraw.currentG.FG = 5
      elseif scancode == "y" then
        kDraw.currentG.FG = 6
      elseif scancode == "u" then
        kDraw.currentG.FG = 7
      elseif scancode == "i" then
        kDraw.currentG.FG = 8
      elseif scancode == "o" then
        kDraw.currentG.FG = 9
      elseif scancode == "p" then
        kDraw.currentG.FG = 0
      elseif scancode == "a" then
        kDraw.currentB.FG = 1
      elseif scancode == "s" then
        kDraw.currentB.FG = 2
      elseif scancode == "d" then
        kDraw.currentB.FG = 3
      elseif scancode == "f" then
        kDraw.currentB.FG = 4
      elseif scancode == "g" then
        kDraw.currentB.FG = 5
      elseif scancode == "h" then
        kDraw.currentB.FG = 6
      elseif scancode == "j" then
        kDraw.currentB.FG = 7
      elseif scancode == "k" then
        kDraw.currentB.FG = 8
      elseif scancode == "l" then
        kDraw.currentB.FG = 9
      end
    elseif kDraw.showBG_RGB then
      -- do stuff when picking BG RGB
      if scancode == "q" then
        kDraw.currentG.BG = 1
      elseif scancode == "w" then
        kDraw.currentG.BG = 2
      elseif scancode == "e" then
        kDraw.currentG.BG = 3
      elseif scancode == "r" then
        kDraw.currentG.BG = 4
      elseif scancode == "t" then
        kDraw.currentG.BG = 5
      elseif scancode == "y" then
        kDraw.currentG.BG = 6
      elseif scancode == "u" then
        kDraw.currentG.BG = 7
      elseif scancode == "i" then
        kDraw.currentG.BG = 8
      elseif scancode == "o" then
        kDraw.currentG.BG = 9
      elseif scancode == "p" then
        kDraw.currentG.BG = 0
      elseif scancode == "a" then
        kDraw.currentB.BG = 1
      elseif scancode == "s" then
        kDraw.currentB.BG = 2
      elseif scancode == "d" then
        kDraw.currentB.BG = 3
      elseif scancode == "f" then
        kDraw.currentB.BG = 4
      elseif scancode == "g" then
        kDraw.currentB.BG = 5
      elseif scancode == "h" then
        kDraw.currentB.BG = 6
      elseif scancode == "j" then
        kDraw.currentB.BG = 7
      elseif scancode == "k" then
        kDraw.currentB.BG = 8
      elseif scancode == "l" then
        kDraw.currentB.BG = 9
      end
    else
      -- catch all, append cmdBuffer
      kDraw.cmdBuffer = kDraw.cmdBuffer .. scancode
    end
  elseif scancode == ";" then -- last key of 3rd row
    if kDraw.showFG_RGB then
        kDraw.currentB.FG = 0
    elseif kDraw.showBG_RGB then
        kDraw.currentB.BG = 0
    end
  end
  -- overlayStats.handleKeyboard(key) -- Should always be called last
end


function love.mousepressed(x, y, button, istouch, presses )
  -- check if click is inside canvas
  if app.charX > 39 and app.charX < 80 and app.charY > 12 and app.charY < 38 then
    kDraw.cmdBuffer = "gotoXY ".. app.charX - 39 .. " " .. app.charY - 12
    kDraw.parseCmd = true
  end
  -- if in ink mode, fillPoint at cursor
  -- not correct ... check love update for love.mouse.isDown for continual updating
  if kDraw.mode == "ink" then
    kDraw.cmdBuffer = "fillPoint ".. app.charX - 39 .. " " .. app.charY - 12
    kDraw.parseCmd = true
  end
end


function love.touchpressed(id, x, y, dx, dy, pressure)

  -- change to paint scene on any touch
  app.scene = "paint"

  -- overlayStats.handleTouch(id, x, y, dx, dy, pressure) -- Should always be called last
end
