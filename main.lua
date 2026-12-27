
-- Audio loading Libary, taken from github --
    local loveFFT = require("lovefft") -- load it in
    local audioPath = "audio.ogg" -- what audio  we want to play
    local audio = love.audio.newSource(audioPath, "static") -- creates the item of the audio for LOVE
    local fftSize = 128 -- how 'detailed'
    local fftArray = {} -- the output

    loveFFT:init(fftSize) -- confg 1
    loveFFT:setSoundData(audioPath) -- the audio being used 
    -- loveFFT:updatePlayTime(audio:tell()) to update the position/data, perferred. Shove in love.update. Every second or when you want to update the data

-- Audio loading end-- 

function love.load()
    W, H = love.graphics.getDimensions() -- gets width and height

    love.graphics.setDefaultFilter("nearest","nearest")
    -- duck stuff
    duck = love.graphics.newImage('assets/duck.png')
    duckImage = {}
    duckImage[1] = love.graphics.newQuad(0,1,20,21,duck)
    duckImage[2] = love.graphics.newQuad(20,1,20,21,duck)
    -- end
    --background stuff
    bg = love.graphics.newImage('assets/bg.png')
    bgXS = (love.graphics.getHeight()/bg:getHeight())
    bgYS = (love.graphics.getWidth()/bg:getWidth())
    -- end
    audio:play()
    

    fftTimer = 0
    fftInt = 0.1 -- 1/30 = 0.033, 1/20 = 0.05, etc etc.
    -- 0.1 is good fr looks
    -- 0.5

    prevArray = {}
    x1 = {}
    y1 = {}
    x2 = {}
    y2 = {}

    ob = 0
    obSpeed = 100

    xcoor1 = 0
    ycoor1 = 0
    xcoor2 = 0
    ycoor2 = 0

    sF1 = 0 -- timer for spawn flash
    pipeDistance = 250

    -- player --
    pX = 0
    pY = 0
    pW = 0
    pH = 0

    duckBW, duckBH = 20,21
    duckScale = 6
    duckH = (duckBH*duckScale)
    duckW = (duckBW*duckScale)
    duckOX = duckBW /2
    duckOY = duckBH /2
    duckDX = 500+(duckH/2)
    duckDY = 100+(duckW/2)
    duckX = 0
    duckY = 0
    duckI = 1

    timer = 0

    play = 1
    score = 0
end


function love.update(dt)
    -- why nill
if play then    

    fftTimer = fftTimer + dt
    if fftTimer >= fftInt then
        fftTimer = 0
        local audioFFTDelay = 0 -- can be 0, 0 is current. This is for display offset
        if (audio:tell()-audioFFTDelay) > 0 then
            
            loveFFT:updatePlayTime((audio:tell()-audioFFTDelay))
        end

        prevArray = {}
        for i=1, #fftArray do -- copys current data to a another for storage
            prevArray[i] = fftArray[i]
        end
    end


    -- obsecitical stuff
    ob = ob + dt
    if ob >= 5 and not(obPlay) and #x1 > 0 then
        xcoor1,ycoor1,xcoor2,ycoor2 = pipe()
        ob = 0
        spawnFlash = true
        
    elseif obPlay then
        xcoor1 = xcoor1 + obSpeed*dt
    end
    
    if xcoor1 == nil then
        xcoor1 = 0
    end
    if xcoor1 > love.graphics.getWidth() then
        obPlay = false
    end

    if spawnFlash then
        sF1 = sF1 + dt
    end


    -- player stuff
        -- grav
        if love.keyboard.isDown("space") then
            duckDY = duckDY - 50*dt*2
            duckA = math.rad(-25)
            duckFlapActive = 1
        else
            duckDY = duckDY + 50*dt*2
            duckA = math.rad(25)
            duckI = 1
            duckFlapActive = 0
        end
        -- anima
        if duckFlapActive == 1 then
            timer = timer + dt*5

            if timer >= 2 then
                timer = 0
            elseif timer >= 1 then
                duckI = 2
            else
                duckI = 1
            end

        else
            duckI = 1
        end
        -- sellion
        if duckDY + duckH/2 >= love.graphics.getHeight() then
            duckDY = (H-(duckH/2))
            duckA = 0
        end
        if duckDY - (duckH / 2) <= 0 then
            duckDY = duckH / 2
        end
        -- hit box w/ pipes
        if obPlay then
            local dX = duckDX - (duckW/2)
            local dY = duckDY - (duckH/2)
            local hitBottom = checkCollision(dX,dY, duckW, duckH, xcoor1, ycoor1, xcoor2, ycoor2)
            local hitTop = checkCollision(dX, dY, duckW, duckH,xcoor1, 0, xcoor2, (ycoor1-pipeDistance))

            if hitBottom or hitTop then
                obPlay = false
                play = false
                print("hit!")

            end
        end

        -- score
        score = score + dt*5


    else
        love.timer.sleep(3)
        error("Duck crashed into the pipe! Your final score"..math.floor(score))
    end
end


function love.draw()
    love.graphics.setColor(1,1,1)
    love.graphics.draw(bg,0,0,0,bgYS,bgXS)

    if (#prevArray > 0 ) then -- if prev prevArray isnt empty, # gets the number of drawers
        drawBars(prevArray,1,0,0) -- draws the previous bars.
    end

    fftArray = loveFFT:get()
    fftArray = filter(fftArray, 0.01, 2, "filter") -- main filter
    x1 = {}
    y1 = {}
    x2 = {}
    y2 = {}
    love.graphics.setColor(1,1,1)
    drawBars(fftArray,1,1,1,true,0,0,1)

    love.graphics.print("hello this is a test")

    love.graphics.setColor(0,.5,0)
    love.graphics.rectangle("fill", xcoor1, ycoor1,xcoor2,ycoor2) -- bottom half, determing factor
    love.graphics.rectangle("fill", xcoor1, 0,xcoor2,ycoor1-pipeDistance) -- top half, what is telled from above

    sF()

    love.graphics.setColor(1,1,1)
    love.graphics.draw(duck,duckImage[duckI],duckDX,duckDY,duckA,duckScale,duckScale, duckOX, duckOY)
    love.graphics.print(math.floor(score),00,500,0,6,6)

end

-- drawBars(dataYouWantDisplayed,RedVal,GreenVal,BlueVal), rgb if for color, 0-1, 1 is 255 0 is well, 0.
function drawBars(fftArray,r,g,b,two,r2,g2,b2)
    -- noo sound rcash fix
    if #fftArray == 0 then
        return
    end
    --Audio display testing
    local audioFFTRange = 1 -- min 2 or die, this is the first chuck it will take. default/normal is 8 

    local barWidth = W / #fftArray * audioFFTRange -- lowest 1/8 of the frequency, 800/1024, gets per bar given all. Than times 8 to resize it for our scope
    -- round 1
    love.graphics.setColor(r,g,b)
    for i = 1, (#fftArray / audioFFTRange) do -- first 1/8
        if i <= (#fftArray / audioFFTRange)/8 then
            local barHeight = fftArray[i] * H -- where H is window Height, pulls the current bar value  
            if barHeight > (love.graphics.getHeight()-pipeDistance) then
                barHeight = (love.graphics.getHeight()-pipeDistance)
            end
            love.graphics.rectangle("fill", (i-1) * barWidth, H - barHeight, barWidth, barHeight) 
            if i == 1 then
                table.insert(x1,(i-1) * barWidth)
                table.insert(y1,H - barHeight)
                table.insert(x2,barWidth)
                table.insert(y2,barHeight)
            end
            -- upside down and right
            love.graphics.rectangle("fill", W-((i-1) * barWidth), barHeight, barWidth, -barHeight)
        end
        -- (fill, starting X, dont understand height rn, how width/out from starting x, how tall/up from starting y aka height)
        --love.graphics.rectangle("fill", (i-1)*barWidth, 0, barWidth, barHeight)

        if two and i > (#fftArray / audioFFTRange)/8 then -- fix thi soverrindg the other stuff
        love.graphics.setColor(r2,g2,b2)
            local barHeight = fftArray[i] * H
            love.graphics.rectangle("fill", (i-1) * barWidth, H - barHeight, barWidth, barHeight)
            love.graphics.rectangle("fill", W-((i-1) * barWidth),barHeight, barWidth, -barHeight)
        end
    end
end

--filter out the min and max val
-- 0-1, sometimes pass a little
-- anything above 0.01 for min?
function filter(Mtable,min,max,mode)
local removed = {}

    for i = 1,#Mtable do
    -- min 
        if Mtable[i] <= min and mode =="cap" then
            Mtable[i] = min
        elseif Mtable[i] <= min and mode == "filter" then
            Mtable[i] = 0
            table.insert(removed,i)
        end

    -- max
        if Mtable[i] >= max and mode == "cap" then
            Mtable[i] = max
        elseif Mtable[i] >= max and mode =="filter" then
            Mtable[i] = 0
            table.insert(removed,i)
        end
    end
    -- removeing the invaild
    for i = #removed, 1, -1 do
        table.remove(Mtable,removed[i])
    end

    return Mtable
end


function pipe()
    local choice = math.random(1,#x1)
    obPlay = true
    return x1[1], y1[1], x2[1], y2[1]
end

function sF()
        if spawnFlash and sF1 > 0.1 then
        local r = 255
        local g = 255
        local b = 0
        love.graphics.setBackgroundColor(r/255,g/255,b/255)
    end
    if spawnFlash and sF1 > 0.2 then
        local r = 255
        local g = 255
        local b = 255
        love.graphics.setBackgroundColor(r/255,g/255,b/255)
        spawnFlash = false
        sF1 = 0
        
    end
    if sF1 < 0.1 then
        love.graphics.setBackgroundColor(0,0,0)
    end
end

function checkCollision(x1, y1, w1, h1, x2, y2, w2, h2)
    return x1 < x2 + w2 and
        x2 < x1 + w1 and
        y1 < y2 + h2 and
        y2 < y1 + h1
end