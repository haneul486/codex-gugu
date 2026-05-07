local ObjectPool = {}
ObjectPool.__index = ObjectPool

function ObjectPool.new(size, createObject)
	local self = setmetatable({
		available = {},
		inUse = {},
		createObject = createObject,
	}, ObjectPool)

	for _ = 1, size do
		local object = createObject()
		object.Parent = nil
		table.insert(self.available, object)
	end

	return self
end

function ObjectPool:acquire()
	local object = table.remove(self.available)

	if not object then
		object = self.createObject()
	end

	self.inUse[object] = true
	return object
end

function ObjectPool:release(object)
	if not self.inUse[object] then
		return
	end

	self.inUse[object] = nil
	object.Parent = nil
	table.insert(self.available, object)
end

function ObjectPool:releaseAll()
	for object in pairs(self.inUse) do
		self:release(object)
	end
end

return ObjectPool
