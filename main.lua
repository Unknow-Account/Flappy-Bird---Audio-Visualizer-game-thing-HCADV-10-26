
-- Audio loading Libary, taken from github --
    local loveFFT = require("lovefft") -- load it in
    local audioPath = "audio.mp3" -- what audio  we want to play
    local audio = love.audio.newSource(audioPath, "static") -- creates the item of the audio for LOVE
    local fftSize = 1024 -- how 'detailed'
    local fftArray = {} -- the output

    loveFFT:init(fftSize) -- confg 1
    loveFFT:setSoundData(audioPath) -- the audio being used 
    -- loveFFT:updatePlayTime(audio:tell()) to update the position/data, perferred. Shove in love.update. Every second or when you want to update the data

-- Audio loading end-- 

function love.load()
    W, H = love.graphics.getDimensions() -- gets width and height

    audio:play()
    
end



function love.update()

    local audioFFTDelay = 1 -- can be 0, 0 is current.
    if (audio:tell()-audioFFTDelay) > 0 then
        loveFFT:updatePlayTime((audio:tell()-audioFFTDelay))
    end
end



function love.draw()
--Audio display testing
    local audioFFTRange = 8 -- min 2 or die, this is the first chuck it will take. default/normal is 8 
    fftArray = loveFFT:get() -- loads the data for the given time
    local barWidth = W / fftSize * audioFFTRange -- lowest 1/8 of the frequency, 800/1024, gets per bar given all. Than times 8 to resize it for our scope
    for i = 1, fftSize / audioFFTRange do -- first 1/8
        local barHeight = fftArray[i] * H -- where H is window Height, pulls the current bar value
        --love.graphics.setColor(math.random(0,1),math.random(0,1),math.random(0,1)) -- random color, like actually random
        love.graphics.rectangle("fill", (i-1) * barWidth, H - barHeight, barWidth, barHeight) 
        -- (fill, starting X, dont understand height rn, how width/out from starting x, how tall/up from starting y aka height)
    end

    love.graphics.print("hello this is a test")

end