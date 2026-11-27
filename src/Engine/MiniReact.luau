--!strict
-- Engine/MiniReact.luau — Reconciler React-Lua gọn nhẹ (~230 dòng), cập nhật in-place không giật UI.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Types = require(ReplicatedStorage:WaitForChild("CyberX"):WaitForChild("Shared"):WaitForChild("Types"))

type PropsTable = Types.PropsTable
type ReactElement = Types.ReactElement
type RefObject<T> = Types.RefObject<T>

local MiniReact = {}
MiniReact.Fragment = { __kind = "Fragment" }
MiniReact.Event = setmetatable({}, {
	__index = function(t, k: string)
		local m = { __kind = "Event", name = k }
		rawset(t, k, m)
		return m
	end,
})
MiniReact.Change = setmetatable({}, {
	__index = function(t, k: string)
		local m = { __kind = "Change", name = k }
		rawset(t, k, m)
		return m
	end,
})

local function depsChanged(prev: { any }?, nextDeps: { any }?): boolean
	if prev == nil or nextDeps == nil or #prev ~= #nextDeps then
		return true
	end
	for i = 1, #nextDeps do
		if prev[i] ~= nextDeps[i] then
			return true
		end
	end
	return false
end

local function normalizeChildren(raw: any, out: { { key: any, el: ReactElement } })
	if raw == nil or type(raw) ~= "table" then
		return
	end
	if raw.type ~= nil and raw.props ~= nil then
		local k = if raw.key ~= nil then raw.key else (#out + 1)
		table.insert(out, { key = k, el = raw })
		return
	end
	for idx = 1, #raw do
		local item = raw[idx]
		if item ~= nil then
			normalizeChildren(item, out)
		end
	end
	for k, item in pairs(raw) do
		if type(k) == "string" and type(item) == "table" and item.type ~= nil then
			table.insert(out, { key = if item.key ~= nil then item.key else k, el = item })
		end
	end
end

function MiniReact.createElement(compOrClass: any, props: PropsTable?, ...: any): ReactElement
	local cleanProps: PropsTable = {}
	local key: (string | number)? = nil
	if props ~= nil then
		for k, v in pairs(props) do
			if k == "key" then
				key = v
			else
				cleanProps[k] = v
			end
		end
	end
	local count = select("#", ...)
	local children: any = nil
	if count == 1 then
		children = ...
	elseif count > 1 then
		children = { ... }
	end
	return { type = compOrClass, props = cleanProps, key = key, children = children }
end

function MiniReact.createRef<T>(init: T): RefObject<T>
	return { current = init }
end

-- Trạng thái Hooks hiện hành
local currentFiber: any = nil
local hookIndex = 0
local pendingEffects: { { fiber: any, hook: any } } = {}
local dirtyRoots: { [any]: boolean } = {}
local flushScheduled = false

local reconcileNode: (oldNode: any, newEl: ReactElement?, parentInst: Instance, key: any, root: any) -> any

local function scheduleFlush(root: any)
	dirtyRoots[root] = true
	if flushScheduled then
		return
	end
	flushScheduled = true
	task.defer(function()
		flushScheduled = false
		local queue = {}
		for r in pairs(dirtyRoots) do
			table.insert(queue, r)
		end
		table.clear(dirtyRoots)
		for _, r in ipairs(queue) do
			if r.mounted and r.rootEl ~= nil then
				r.tree = reconcileNode(r.tree, r.rootEl, r.container, "root", r)
			end
		end
		local effects = pendingEffects
		pendingEffects = {}
		for _, item in ipairs(effects) do
			if item.fiber.mounted then
				if item.hook.cleanup ~= nil then
					pcall(item.hook.cleanup)
					item.hook.cleanup = nil
				end
				local ok, res = pcall(item.hook.create)
				if ok and type(res) == "function" then
					item.hook.cleanup = res
				end
			end
		end
	end)
end

local function nextHook(kind: string): any
	local fiber = currentFiber
	assert(fiber ~= nil, "Hooks chỉ được gọi bên trong Function Component")
	hookIndex += 1
	local slot = fiber.hooks[hookIndex]
	if slot == nil then
		slot = { kind = kind }
		fiber.hooks[hookIndex] = slot
	end
	return slot
end

function MiniReact.useState<T>(init: T | (() -> T)): (T, (nextVal: T | ((prev: T) -> T)) -> ())
	local fiber = currentFiber
	local slot = nextHook("state")
	if not slot.initialized then
		slot.initialized = true
		slot.value = if type(init) == "function" then (init :: () -> T)() else init
		slot.dispatch = function(action: any)
			local nextVal = if type(action) == "function" then action(slot.value) else action
			if nextVal ~= slot.value then
				slot.value = nextVal
				fiber.dirty = true
				scheduleFlush(fiber.root)
			end
		end
	end
	return slot.value, slot.dispatch
end

function MiniReact.useRef<T>(init: T): RefObject<T>
	local slot = nextHook("ref")
	if not slot.initialized then
		slot.initialized = true
		slot.value = { current = init }
	end
	return slot.value
end

function MiniReact.useMemo<T>(factory: () -> T, deps: { any }?): T
	local slot = nextHook("memo")
	if not slot.initialized or depsChanged(slot.deps, deps) then
		slot.initialized = true
		slot.deps = deps
		slot.value = factory()
	end
	return slot.value
end

function MiniReact.useCallback<T>(fn: T, deps: { any }?): T
	return MiniReact.useMemo(function()
		return fn
	end, deps)
end

function MiniReact.useEffect(effectFn: () -> (() -> ())?, deps: { any }?)
	local fiber = currentFiber
	local slot = nextHook("effect")
	if not slot.initialized or depsChanged(slot.deps, deps) then
		slot.initialized = true
		slot.deps = deps
		slot.create = effectFn
		table.insert(pendingEffects, { fiber = fiber, hook = slot })
	end
end

local function applyProps(inst: Instance, oldProps: PropsTable, newProps: PropsTable, node: any)
	for k in pairs(oldProps) do
		if newProps[k] == nil and type(k) == "table" then
			if k.__kind == "Event" and node.events[k.name] ~= nil then
				node.events[k.name]:Disconnect()
				node.events[k.name] = nil
			elseif k.__kind == "Change" and node.changes[k.name] ~= nil then
				node.changes[k.name]:Disconnect()
				node.changes[k.name] = nil
			end
		elseif k == "ref" and newProps.ref == nil and oldProps.ref ~= nil then
			if type(oldProps.ref) == "table" then
				oldProps.ref.current = nil
			end
		end
	end

	for k, v in pairs(newProps) do
		if k == "ref" then
			if type(v) == "table" then
				v.current = inst
			elseif type(v) == "function" then
				v(inst)
			end
		elseif type(k) == "table" then
			if k.__kind == "Event" then
				if node.events[k.name] == nil then
					node.events[k.name] = (inst :: any)[k.name]:Connect(function(...)
						local fn = node.eventFns[k.name]
						if fn ~= nil then
							fn(...)
						end
					end)
				end
				node.eventFns[k.name] = v
			elseif k.__kind == "Change" then
				if node.changes[k.name] == nil then
					node.changes[k.name] = inst:GetPropertyChangedSignal(k.name):Connect(function()
						local fn = node.changeFns[k.name]
						if fn ~= nil then
							fn(inst)
						end
					end)
				end
				node.changeFns[k.name] = v
			end
		elseif type(k) == "string" and oldProps[k] ~= v then
			pcall(function()
				(inst :: any)[k] = v
			end)
		end
	end
end

local function unmountNode(node: any)
	if node == nil then
		return
	end
	node.mounted = false
	if node.children ~= nil then
		for _, child in ipairs(node.children) do
			unmountNode(child)
		end
	end
	if node.child ~= nil then
		unmountNode(node.child)
	end
	if node.hooks ~= nil then
		for _, hook in ipairs(node.hooks) do
			if hook.kind == "effect" and hook.cleanup ~= nil then
				pcall(hook.cleanup)
				hook.cleanup = nil
			end
		end
	end
	if node.events ~= nil then
		for _, conn in pairs(node.events) do
			conn:Disconnect()
		end
	end
	if node.changes ~= nil then
		for _, conn in pairs(node.changes) do
			conn:Disconnect()
		end
	end
	if node.props ~= nil and type(node.props.ref) == "table" then
		node.props.ref.current = nil
	end
	if node.instance ~= nil then
		node.instance:Destroy()
	end
end

local function reconcileChildren(oldChildren: { any }?, rawChildren: any, parentInst: Instance, root: any): { any }
	local nextList: { { key: any, el: ReactElement } } = {}
	normalizeChildren(rawChildren, nextList)
	local oldByKey: { [any]: any } = {}
	if oldChildren ~= nil then
		for _, child in ipairs(oldChildren) do
			oldByKey[child.key] = child
		end
	end
	local result: { any } = {}
	local used: { [any]: boolean } = {}
	for _, entry in ipairs(nextList) do
		local prevChild = oldByKey[entry.key]
		used[entry.key] = true
		local mounted = reconcileNode(prevChild, entry.el, parentInst, entry.key, root)
		if mounted ~= nil then
			table.insert(result, mounted)
		end
	end
	if oldChildren ~= nil then
		for _, child in ipairs(oldChildren) do
			if not used[child.key] then
				unmountNode(child)
			end
		end
	end
	return result
end

reconcileNode = function(oldNode: any, newEl: ReactElement?, parentInst: Instance, key: any, root: any): any
	if newEl == nil then
		if oldNode ~= nil then
			unmountNode(oldNode)
		end
		return nil
	end
	if oldNode ~= nil and oldNode.el.type ~= newEl.type then
		unmountNode(oldNode)
		oldNode = nil
	end

	if newEl.type == MiniReact.Fragment then
		local node = oldNode or { kind = "fragment", key = key, mounted = true, children = {} }
		node.el = newEl
		node.children = reconcileChildren(node.children, newEl.children, parentInst, root)
		return node
	elseif type(newEl.type) == "function" then
		local node = oldNode or {
			kind = "component",
			key = key,
			mounted = true,
			hooks = {},
			root = root,
			dirty = true,
		}
		local prevFiber, prevIdx = currentFiber, hookIndex
		currentFiber = node
		hookIndex = 0
		local rendered = newEl.type(newEl.props)
		currentFiber, hookIndex = prevFiber, prevIdx
		node.el = newEl
		node.dirty = false
		node.child = reconcileNode(node.child, rendered, parentInst, key, root)
		return node
	else
		local node = oldNode
		if node == nil then
			local inst = Instance.new(newEl.type :: string)
			if type(key) == "string" then
				inst.Name = key
			end
			node = {
				kind = "host",
				key = key,
				mounted = true,
				instance = inst,
				props = {},
				events = {},
				eventFns = {},
				changes = {},
				changeFns = {},
				children = {},
			}
			applyProps(inst, {}, newEl.props, node)
			node.props = newEl.props
			node.children = reconcileChildren(nil, newEl.children, inst, root)
			inst.Parent = parentInst
		else
			applyProps(node.instance, node.props, newEl.props, node)
			node.props = newEl.props
			node.children = reconcileChildren(node.children, newEl.children, node.instance, root)
			if node.instance.Parent ~= parentInst then
				node.instance.Parent = parentInst
			end
		end
		node.el = newEl
		return node
	end
end

function MiniReact.mount(element: ReactElement, container: Instance)
	local root = { mounted = true, container = container, rootEl = element, tree = nil :: any }
	root.tree = reconcileNode(nil, element, container, "root", root)
	scheduleFlush(root)
	return {
		update = function(_self: any, nextEl: ReactElement)
			if root.mounted then
				root.rootEl = nextEl
				root.tree = reconcileNode(root.tree, nextEl, root.container, "root", root)
			end
		end,
		unmount = function()
			if not root.mounted then
				return
			end
			root.mounted = false
			unmountNode(root.tree)
			root.tree = nil
		end,
	}
end

return MiniReact
