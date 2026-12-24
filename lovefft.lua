-- https://github.com/Gennadiyev/lovefft/ --

--[[
    A simple FFT module for LÖVE.
]]

-- Single-threaded web-compatible version of lovefft.lua
local luafft = require("libs.luafft")
local complex = require("libs.complex")

local loveFFT = {}

-- Helper function to convert real samples to complex numbers (from ffthread.lua)
local function toComplexList(list)
    local complexList = {}
    for i = 1, #list do
        complexList[i] = complex.new(list[i], 0)
    end
    return complexList
end

-- Helper function to extract magnitudes from complex FFT output (from ffthread.lua)
local function postProcess(fftResult, size)
    local output = {}
    local halfSize = size / 2
    for i = 1, halfSize do
        -- Normalize magnitude by fftSize
        output[i] = fftResult[i]:abs() / size
    end
    return output
end

function loveFFT:init(fftSize)
    if fftSize == nil then
        fftSize = 1024
    end
    local fftArray = {}
    for i = 1, fftSize / 2 do
        fftArray[i] = 0
    end
    self.fftSize = fftSize
    self.fftArray = fftArray
end

function loveFFT:setFFTSize(fftSize)
    self:init(fftSize)
end

function loveFFT:getFFTSize()
    return self.fftSize
end

function loveFFT:getFFTArray()
    return self.fftArray
end

function loveFFT:setSoundData(soundDataOrPath)
    if type(soundDataOrPath) == "string" then
        self.soundData = love.sound.newSoundData(soundDataOrPath)
    elseif type(soundDataOrPath) == "userdata" and soundDataOrPath:typeOf("SoundData") then
        self.soundData = soundDataOrPath
    else
        error("Invalid sound data or path.")
    end
    self.sampleRate = self.soundData:getSampleRate()
    self.bitDepth = self.soundData:getBitDepth()
    self.channelCount = self.soundData:getChannelCount()
    self.totalSamples = self.soundData:getSampleCount()
end

function loveFFT:getSoundData()
    return self.soundData
end

function loveFFT:updatePlayTime(time)
    self.playPosition = time
    self:push()
end

function loveFFT:setPlayPosition(time)
    self.playPosition = time
end

function loveFFT:getPlayPosition()
    return self.playPosition
end

function loveFFT:push()
    if not self.soundData or not self.playPosition then return end

    local sample = math.floor(self.playPosition * self.sampleRate)
    local toFFT = {}

    for i = 1, self.fftSize do
        local idx = sample + i - 1
        local val = 0
        -- Prevent out-of-bounds crash near the end of the song
        if idx >= 0 and idx < self.totalSamples then
            for j = 1, self.channelCount do
                val = val + self.soundData:getSample(idx, j)
            end
        end
        toFFT[i] = val
    end

    -- Compute FFT synchronously on the main thread
    local complexInput = toComplexList(toFFT)
    local fftResult = luafft.fft(complexInput, false)
    self.fftArray = postProcess(fftResult, self.fftSize)
end

function loveFFT:get()
    return self.fftArray, true
end

function loveFFT:release()
    -- Nothing to release without threads
end

-- Aliases
loveFFT.pop = loveFFT.get
loveFFT.destroy = loveFFT.release
loveFFT.tell = loveFFT.getPlayPosition

return loveFFT
