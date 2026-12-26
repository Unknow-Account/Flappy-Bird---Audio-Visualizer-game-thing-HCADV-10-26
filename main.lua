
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
end



function love.update(dt)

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
    if ob >= 5 and not(obPlay) then
        xcoor1,ycoor1,xcoor2,ycoor2 = pipe()
        ob = 0
        spawnFlash = true
        
    elseif obPlay then
        xcoor1 = xcoor1 + obSpeed*dt
    end

    if xcoor1 > love.graphics.getWidth() then
        obPlay = false
    end

end



function love.draw()

    if (#prevArray > 0 ) then -- if prev prevArray isnt empty, # gets the number of drawers
        drawBars(prevArray,1,0,0) -- draws the previous bars.
    end

    fftArray = loveFFT:get()
    fftArray = filter(fftArray, 0.01, 2, "filter") -- main filter
    love.graphics.setColor(1,1,1)
    x1 = {}
    y1 = {}
    x2 = {}
    y2 = {}
    drawBars(fftArray,1,1,1,true,0,1,0)

    love.graphics.print("hello this is a test")

    love.graphics.setColor(0,1,0)
    love.graphics.rectangle("fill", xcoor1, ycoor1,xcoor2,ycoor2) -- bottom half, determing factor
    love.graphics.rectangle("fill", xcoor1, 0,xcoor2,ycoor1-100) -- top half, what is telled from above


    if spawnFlash then
        local r = 255
        local g = 255
        local b = 0
        love.graphics.setBackgroundColor(r/255,g/255,b/255)
        r = 255
        g = 255
        b = 255
        love.graphics.setBackgroundColor(r/255,g/255,b/255)
        love.graphics.setBackgroundColor(0,0,0)
        spawnFlash = false
    end
end

-- drawBars(dataYouWantDisplayed,RedVal,GreenVal,BlueVal), rgb if for color, 0-1, 1 is 255 0 is well, 0.
function drawBars(fftArray,r,g,b,two,r2,g2,b2)
    --Audio display testing
    local audioFFTRange = 1 -- min 2 or die, this is the first chuck it will take. default/normal is 8 

    local barWidth = W / #fftArray * audioFFTRange -- lowest 1/8 of the frequency, 800/1024, gets per bar given all. Than times 8 to resize it for our scope
    -- round 1
    love.graphics.setColor(r,g,b)
    for i = 1, (#fftArray / audioFFTRange)/8 do -- first 1/8
        local barHeight = fftArray[i] * H -- where H is window Height, pulls the current bar value  
        love.graphics.rectangle("fill", (i-1) * barWidth, H - barHeight, barWidth, barHeight) 
        if i == 1 then
            table.insert(x1,(i-1) * barWidth)
            table.insert(y1,H - barHeight)
            table.insert(x2,barWidth)
            table.insert(y2,barHeight)
        end
        -- (fill, starting X, dont understand height rn, how width/out from starting x, how tall/up from starting y aka height)
        --love.graphics.rectangle("fill", (i-1)*barWidth, 0, barWidth, barHeight)
    end
    if two then -- fix thi soverrindg the other stuff
        love.graphics.setColor(r2,g2,b2)
        for i=math.floor(((#fftArray / audioFFTRange)/8)+1),(#fftArray / audioFFTRange) do
            local barHeight = fftArray[i] * H
            love.graphics.rectangle("fill", (i-1) * barWidth, H - barHeight, barWidth, barHeight)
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
    return x1[choice], y1[choice], x2[choice], y2[choice]
end