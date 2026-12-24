--!strict
-- Rumus gerak yang dipakai banyak makhluk: pelunakan, campuran keadaan, dan sayap berbulu.
local Shapes = require(game:GetService("ReplicatedStorage"):WaitForChild("Makhluk"):WaitForChild("Shapes")) :: any

local Ik = require(script.Parent.Ik) :: any

local V = Vector3.new
local Gerak = {}

local SETTLED = 0.055 -- bagian dari panjang langkah; telapak sedekat ini dari tempatnya sudah berdiri rapi
local SETTLE_RATE = 0.9 -- putaran langkah per detik saat merapikan kaki
local MOST_RATE = 1.7

function Gerak.ease(value: number): number
	local clamped = math.clamp(value, 0, 1)
	return clamped * clamped * (3 - 2 * clamped)
end

-- jalan, lari, dan terbang dari rencana server
function Gerak.blend(state: any, plan: any, sample: any, now: number, deltaTime: number)
	local flying = plan.mode == "terbang"
	state:approach("walk", if sample.moving and not flying then 1 else 0, 5, deltaTime)
	state:approach("run", if sample.moving and plan.mode == "kabur" then 1 else 0, 5, deltaTime)
	state:approach("fly", if flying and not sample.arrived then 1 else 0, 2.2, deltaTime)
	state:approach("look", if plan.mode == "lihat" or plan.mode == "dekati" then 1 else 0, 2, deltaTime)
	state:approach("startle", if plan.mode == "kabur" and now < plan.start then 1 else 0, 10, deltaTime)
end

-- Kaki yang melangkah di tanah. Tiap kaki punya tulang Paha, Betis, dan Telapak bernomor sama.
export type Leg = {
	hip: Vector3,
	foot: Vector3,
	upper: number,
	lower: number,
	ankle: number,
	pole: Vector3,
	phase: number,
}

-- Telapak menempel di satu titik dunia selama menapak, juga saat badan berbelok atau berhenti.
-- Irama langkah ikut jarak jalan dan belokan; waktu diam kaki melangkah kecil sampai kembali ke tempatnya.
-- Hasil: letak tiap telapak di ruang tubuh, arah hadapnya, tinggi angkatnya 0..1, dan hitungan langkah sejauh ini.
export type Step = { spot: Vector3, yaw: number, high: number }
function Gerak.plant(state: any, legs: { any }, stride: number, lift: number, time: number): ({ Step }, number)
	local steps = {}
	local scale = if state.scale > 0 then state.scale else 1
	if typeof(state.position) ~= "Vector3" then
		-- tanpa letak dunia (pemeriksaan pose): langkah lurus biasa
		local gait = state.distance / scale / stride
		for index, leg in legs do
			local step = Ik.step(gait + leg.phase, stride, lift) * state.walk
			steps[index] = { spot = leg.foot + step, yaw = 0, high = step.Y / lift }
		end
		return steps, gait
	end
	local walkway = state.feet
	if walkway == 0 then
		walkway = {
			at = {},
			gait = 0,
			time = time,
			position = state.position,
			heading = state.heading,
			move = Vector3.zero,
			spin = 0,
			wide = 0,
		}
		for index, leg in legs do
			local home = CFrame.new(state.position) * CFrame.Angles(0, state.heading, 0) * (leg.foot * scale)
			walkway.wide = math.max(walkway.wide, (leg.foot * V(1, 0, 1)).Magnitude)
			walkway.at[index] = {
				from = home,
				now = home,
				fromYaw = state.heading,
				yaw = state.heading,
				swing = false,
				high = 0,
				off = 0,
				begin = 0,
			}
		end
		state.feet = walkway
	end
	local deltaTime = math.clamp((time - walkway.time) % 3600, 0, 0.1)
	if deltaTime > 0 then
		local keep = math.exp(-10 * deltaTime)
		walkway.move = ((state.position - walkway.position) / deltaTime * V(1, 0, 1)):Lerp(walkway.move, keep)
		walkway.spin += ((state.heading - walkway.heading) / deltaTime - walkway.spin) * (1 - keep)
	end
	walkway.time, walkway.position, walkway.heading = time, state.position, state.heading

	local settled = SETTLED * stride
	local base = CFrame.new(state.position) * CFrame.Angles(0, state.heading, 0)
	local rate = (walkway.move.Magnitude / scale + math.abs(walkway.spin) * walkway.wide * 0.9) / stride
	local most = math.max(MOST_RATE, rate * 1.15)
	local going = rate > 0.12
	local off, lifted = 0, false
	for index, leg in legs do
		local foot = walkway.at[index]
		lifted = lifted or foot.swing
		if not foot.swing then
			foot.off = ((base * (leg.foot * scale) - foot.now) * V(1, 0, 1)).Magnitude / scale
			off = math.max(off, foot.off)
		end
	end
	if off > settled or lifted then
		rate = math.max(rate, SETTLE_RATE)
	end
	-- kaki yang tertinggal jauh membuat langkah lebih cepat, supaya tungkai tidak tertarik
	if off > stride * 0.35 then
		rate *= 1 + math.min(off / stride - 0.35, 0.4) * 3.5
	end
	rate = math.min(rate, most)
	walkway.gait += rate * deltaTime

	-- tempat mendarat: posisi diam telapak di tengah masa menapak berikutnya
	local ahead = if rate > 0 then math.min(Ik.DUTY / 2 / rate, 1.2) else 0
	local heading = state.heading + walkway.spin * ahead
	local middle = CFrame.new(state.position + walkway.move * ahead) * CFrame.Angles(0, heading, 0)
	for index, leg in legs do
		local foot = walkway.at[index]
		local at = (walkway.gait + leg.phase) % 1
		local due = at >= Ik.DUTY and at < Ik.DUTY + 0.15 and (going or foot.off > settled)
		if at >= Ik.DUTY and (foot.swing or due) then
			if not foot.swing then
				foot.swing, foot.from, foot.fromYaw, foot.begin = true, foot.now, foot.yaw, at
			end
			local swing = (at - foot.begin) / (1 - foot.begin)
			local over = Gerak.ease(swing)
			foot.now = foot.from:Lerp(middle * (leg.foot * scale), over)
			foot.yaw = foot.fromYaw + (heading - foot.fromYaw) * over
			foot.high = math.sin(swing * math.pi)
		elseif foot.swing then
			foot.swing, foot.high = false, 0
		end
		local spot = base:PointToObjectSpace(V(foot.now.X, state.position.Y, foot.now.Z)) / scale
		steps[index] = {
			spot = spot + V(0, leg.foot.Y + foot.high * lift, 0),
			yaw = foot.yaw - state.heading,
			high = foot.high,
		}
	end
	return steps, walkway.gait
end

-- Paha, betis, dan telapak dari hasil `plant`.
function Gerak.feet(pose: any, body: CFrame, steps: { Step }, legs: { Leg })
	for index, leg in legs do
		local step = steps[index]
		local spot = step.spot
		-- tidak pernah lebih jauh dari panjang tungkai
		local hip = body * leg.hip
		local drop = hip.Y - spot.Y - leg.ankle
		local out = V(spot.X - hip.X, 0, spot.Z - hip.Z)
		local most = math.sqrt(math.max(0.04, (leg.upper + leg.lower - 0.02) ^ 2 - drop * drop))
		if out.Magnitude > most then
			spot = V(hip.X, spot.Y, hip.Z) + out.Unit * most
		end
		pose["Paha" .. index], pose["Betis" .. index] =
			Ik.solve(hip, spot + V(0, leg.ankle, 0), leg.upper, leg.lower, leg.pole)
		pose["Telapak" .. index] = CFrame.new(spot)
			* CFrame.Angles(0, step.yaw, 0)
			* CFrame.Angles(-step.high * 0.35, 0, 0)
	end
end

-- Hitung lompatan dari rencana: jumlahnya dibulatkan, jadi makhluk selalu mendarat tepat saat sampai.
function Gerak.hopBlend(state: any, plan: any, sample: any, stride: number)
	if state.hopPlan ~= plan then
		state.hopPlan = plan
		state.hopFrom = state.phase % 1
		local total = sample.travelled + sample.remaining
		state.hopCount = math.max(1, math.round(state.hopFrom + total / stride)) - state.hopFrom
		state.hopTotal = total
	end
	if state.hopTotal > 0 then
		state.phase = state.hopFrom + sample.travelled / state.hopTotal * state.hopCount
		state.stride = state.hopTotal / state.hopCount
	else
		state.phase = 0
	end
end

-- Satu lompatan: diam menapak, melayang, mendarat. `shift` menahan badan di tempat selama kaki menapak.
export type Hop = { shift: CFrame, air: number, arc: number, crouch: number, tilt: number }
function Gerak.hop(state: any, height: number, ground: number): Hop
	local walk = state.walk
	local phase = state.phase % 1
	local span = 1 - ground - 0.1
	local air = math.clamp((phase - ground) / span, 0, 1)
	local arc = math.sin(air * math.pi) * walk
	local push = math.sin(math.clamp(phase / ground, 0, 1) * math.pi)
	local land = math.sin(math.clamp((phase - 0.9) / 0.1, 0, 1) * math.pi)
	return {
		shift = CFrame.new(0, arc * height, -(Gerak.ease(air) - phase) * state.stride * walk),
		air = air,
		arc = arc,
		crouch = (push * 0.18 + land * 0.12) * walk,
		tilt = if air > 0 and air < 1 then math.cos(air * math.pi) * 0.35 * walk else 0,
	}
end

export type Wing = {
	arm: number,
	hand: number,
	inner: number,
	outer: number,
	innerLength: number,
	outerLength: number,
	width: number,
	thickness: number,
	top: any,
	cover: any,
	tip: any,
	line: any?,
}

-- Sayap berbulu dua ruas. X = ke luar, Z = ke arah ujung bulu, Y = sisi atas.
-- Bulu ujung punya sendi sendiri, jadi bisa mengembang dan menutup seperti kipas.
local function feather(add: any, at: CFrame, wing: Wing, length: number, side: number, style: any)
	local half, base = wing.width / 2, length * 0.74
	add("Part", V(wing.width, base, wing.thickness), at * CFrame.new(0, base / 2, 0), style)
	Shapes.triangle(
		add,
		at * V(side * half, base, 0),
		at * V(-side * half, base, 0),
		at * V(side * half, length, 0),
		wing.thickness,
		style
	)
	if wing.line then
		Shapes.rod(add, at * V(0, length * 0.32, 0), at * V(0, length * 0.76, 0), wing.thickness * 1.5, wing.line)
	end
end

local LAYER = 0.026 -- beda tinggi antarbulu, supaya tidak ada dua permukaan yang berimpit

function Gerak.wing(rig: any, name: string, side: number, wing: Wing)
	local arm = rig:bone(name .. "Lengan")
	Shapes.rod(arm, V(0, 0, 0), V(side * wing.arm, 0, 0), wing.thickness * 3, wing.cover)
	for index = 1, wing.inner do
		local t = (index - 0.5) / wing.inner
		local at = Shapes.frame(V(side * wing.arm * t, (index % 2) * LAYER, 0), V(side * 0.08 * t, 0, 1), V(0, 1, 0))
		feather(arm, at, wing, wing.innerLength * (0.82 + 0.18 * t), side, wing.top)
	end
	arm(
		"Part",
		V(wing.arm, wing.thickness, wing.innerLength * 0.36),
		CFrame.new(side * wing.arm * 0.5, 0.06, wing.innerLength * 0.18),
		wing.cover
	)
	local hand = rig:bone(name .. "Tangan")
	Shapes.rod(hand, V(0, 0, 0), V(side * wing.hand, 0, 0), wing.thickness * 2.4, wing.cover)
	for index = 1, wing.outer do
		local t = (index - 0.5) / wing.outer
		feather(
			rig:bone(name .. "Bulu" .. index),
			Shapes.frame(Vector3.zero, V(0, 0, 1), V(0, 1, 0)),
			wing,
			wing.outerLength * (0.84 + 0.16 * math.sin(t * math.pi)),
			side,
			if index % 2 == 0 then wing.tip else wing.top
		)
	end
end

-- `root` = pangkal sayap saat terbang. `fold` 0..1 melipatnya ke samping badan: lengan ke depan, bulu ke bawah.
-- `rest` = pangkal sayap saat terlipat, sumbu Y ke atas dan -Z ke depan; `slant` = kemiringan bulu ke belakang.
export type WingPose = {
	root: CFrame,
	rest: CFrame,
	flap: number,
	bend: number,
	fold: number,
	slant: number,
	spread: number?,
}
function Gerak.poseWing(pose: any, name: string, side: number, wing: Wing, at: WingPose)
	local fold = at.fold
	local forward = V(0, -math.sin(at.slant), -math.cos(at.slant))
	local rest = at.rest
		* CFrame.fromMatrix(Vector3.zero, forward * side, V(side, 0, 0), (forward * side):Cross(V(side, 0, 0)))
	local arm = (at.root * CFrame.Angles(0, 0, side * at.flap)):Lerp(rest, fold)
	local turn = 2.45 * fold
	-- ujung sayap tidak menekuk selama melipat, supaya bulunya tetap di bawah lengan
	local bend = at.bend * math.max(0, 1 - fold * 4)
	local hand = arm
		* CFrame.new(side * wing.arm, -0.08 * math.min(1, fold * 5), 0)
		* CFrame.Angles(0, 0, side * bend)
		* CFrame.Angles(0, -side * turn, 0)
	pose[name .. "Lengan"], pose[name .. "Tangan"] = arm, hand
	for index = 1, wing.outer do
		local t = (index - 0.5) / wing.outer
		local open = (0.12 + 1.15 * t * t) * (at.spread or 1)
		local shut = turn - 0.12 - 0.02 * index
		local angle = open + (shut - open) * fold
		pose[name .. "Bulu" .. index] = hand
			* CFrame.new(side * (wing.width / 2 + (wing.hand - wing.width / 2) * t), -0.06 - index * LAYER, 0)
			* CFrame.Angles(0, side * angle, 0)
	end
end

return Gerak
