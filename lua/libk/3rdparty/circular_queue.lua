--[[
The MIT License (MIT)

Copyright (c) 2014 David Mentler

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
]]--

--[[
- vugi99 / Voltaism

This was not working when the list was expanded. I fixed it by adding count inside the table to avoid problems.
]]--


--[[
	= Circular Queue =
	   
	Store queued objects efficiently. This utility saves memory by tricking lua
	 to store the queue using backing arrays, making it way faster than
	 inserting into a tables first index.
	   
	queue = CircularQueue( <size = 8> )
 
	queue:Add( entry )
 
	queue:Peek()
	queue:Pop()
 
	queue:IsEmpty()
	queue:Count()
]]--
 
local META = {}
META.__index = META

function META:Add(entry)
    if self.count == self.capacity then
        local oldCapacity = self.capacity
        local newCapacity = oldCapacity * 2

        local newData = {}
        for i = 0, self.count - 1 do
            local oldIndex = (self.readIndex + i - 1) % oldCapacity + 1
            newData[i + 1] = self[oldIndex]
            self[oldIndex] = nil
        end

        for i = 1, self.count do
            self[i] = newData[i]
        end

        self.readIndex = 1
        self.writeIndex = self.count + 1
        self.capacity = newCapacity
    end

    self[self.writeIndex] = entry
    self.writeIndex = (self.writeIndex % self.capacity) + 1
    self.count = self.count + 1
end

function META:Peek()
    if self.count == 0 then return nil end
    return self[self.readIndex]
end

function META:IsEmpty()
    return self.count == 0
end

function META:Pop()
    if self.count == 0 then return nil end

    local val = self[self.readIndex]
    self[self.readIndex] = nil

    self.readIndex = (self.readIndex % self.capacity) + 1
    self.count = self.count - 1

    return val
end

function META:Count()
    return self.count
end

function CircularQueue(size)
    local obj = {
        readIndex = 1,
        writeIndex = 1,
        capacity = size or 8,
        count = 0
    }
    return setmetatable(obj, META)
end