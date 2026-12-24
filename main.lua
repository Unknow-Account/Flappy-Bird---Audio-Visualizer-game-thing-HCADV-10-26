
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
    fftInt = 0.5 -- 1/30 = 0.033, 1/20 = 0.05, etc etc.

    prevArray = {}
end



function love.update(dt)

    fftTimer = fftTimer + dt
    if fftTimer >= fftInt then
        fftTimer = 0
        local audioFFTDelay = 0 -- can be 0, 0 is current. This is for display offset
        if (audio:tell()-audioFFTDelay) > 0 then
            for i=1, #fftArray do -- copys current data to a another for storage
                prevArray[i] = fftArray[i]
            end
            loveFFT:updatePlayTime((audio:tell()-audioFFTDelay))
        end
    end
end



function love.draw()

    if (#prevArray > 0 ) then -- if prev prevArray isnt empty, # gets the number of drawers
        drawBars(prevArray,1,0,0) -- draws the previous bars.
    end
    fftArray = loveFFT:get()
    drawBars(fftArray,1,1,1)

    love.graphics.print("hello this is a test")

end

-- drawBars(dataYouWantDisplayed,RedVal,GreenVal,BlueVal), rgb if for color, 0-1, 1 is 255 0 is well, 0.
function drawBars(fftArray,r,g,b)
    --Audio display testing
    local audioFFTRange = 8 -- min 2 or die, this is the first chuck it will take. default/normal is 8 

    local barWidth = W / fftSize * audioFFTRange -- lowest 1/8 of the frequency, 800/1024, gets per bar given all. Than times 8 to resize it for our scope
    love.graphics.setColor(r,g,b)
    for i = 1, fftSize / audioFFTRange do -- first 1/8
        local barHeight = fftArray[i] * H -- where H is window Height, pulls the current bar value
        --love.graphics.setColor(math.random(0,1),math.random(0,1),math.random(0,1)) -- random color, like actually random
        love.graphics.rectangle("fill", (i-1) * barWidth, H - barHeight, barWidth, barHeight) 
        -- (fill, starting X, dont understand height rn, how width/out from starting x, how tall/up from starting y aka height)
        love.graphics.rectangle("fill", (i-1)*barWidth, 0, barWidth, barHeight)
        if i == 1 then
            print(fftArray[i])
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

    for i = #removed, 1, -1 do
        table.remove(Mtable,removed[i])
    end

    return Mtable
end