--- kalamANSI
-- Command Line ANSI Art Drawing App

-- configurations
love.filesystem.setIdentity("kalamansi") -- for R36S file system compatibility
love.mouse.setVisible( false ) -- make mouse cursor invis, use bitmap cursor
love.graphics.setDefaultFilter("nearest", "nearest") -- for nearest neighbour, pixelart style
love.keyboard.setKeyRepeat(false) -- disallows held down key to repeat

-- global libraries
json = require("lib.json")
ansi = require("lib.ansi")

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


-- Local Variables
local app = {}
app.scene = "wireframe" -- valid are "title", "wireframe", "paint"
app.cursor = "•" -- font glpyh for current cursor mode
app.charX = 0 -- X coordinate based on scaled font
app.charY = 0 -- Y coordinate based on scaled font

local tpLayer = {}
tpLayer[1] = tpaint.newLayer(42,144) -- test a default layer (50x160 screen fill is 42 rows, 144 chars)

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

  -- overlayStats.draw() -- Should always be called last
end

function love.update(dt)
  -- charX and charY update by mouse
  app.charX = math.floor(love.mouse.getX()/FONT_WIDTH)
  app.charY = math.floor(love.mouse.getY()/FONT_HEIGHT)

  -- rising timers
  timer[1] = timer[1] + dt
  if timer[1] >= 1 then timer[1] = 0 end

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

function love.keypressed(key)
  if key == "escape" and love.system.getOS() ~= "Web" then
    love.event.quit()
  elseif key == "return" then
    app.scene = "paint"
  end
  -- overlayStats.handleKeyboard(key) -- Should always be called last
end

function love.touchpressed(id, x, y, dx, dy, pressure)

  -- change to paint scene on any touch
  app.scene = "paint"

  -- overlayStats.handleTouch(id, x, y, dx, dy, pressure) -- Should always be called last
end
